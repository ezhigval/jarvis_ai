import Foundation
import SQLite3

public final class SQLiteMemoryStore: MemoryStoreProtocol {

    private let db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.jarvis.memory.sqlite")

    public init(dbURL: URL) throws {
        let directoryURL = dbURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true, attributes: nil)

        var connection: OpaquePointer?
        if sqlite3_open(dbURL.path, &connection) != SQLITE_OK {
            defer { if connection != nil { sqlite3_close(connection) } }
            throw SQLiteMemoryError.connection("Unable to open database at \(dbURL.path)")
        }
        self.db = connection

        let createTableSQL = """
        CREATE TABLE IF NOT EXISTS memories (
            id TEXT PRIMARY KEY,
            type TEXT NOT NULL,
            content TEXT NOT NULL,
            embedding BLOB NOT NULL,
            importance REAL NOT NULL,
            last_used REAL NOT NULL,
            created_at REAL NOT NULL DEFAULT (strftime('%s','now')),
            source TEXT
        );
        """

        if sqlite3_exec(self.db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            throw SQLiteMemoryError.execution("Unable to create memories table")
        }
    }

    deinit {
        if let db {
            sqlite3_close(db)
        }
    }

    // MARK: - Public API

    public func store(_ item: MemoryItem) async throws {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    try self.storeSync(item)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func fetchRelevantMemories(for embedding: [Float], limit: Int) async throws -> [MemoryItem] {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    let allItems = try self.loadAllMemoriesSync()
                    let scored = allItems.map { item in
                        (item, cosineSimilarity(embedding, item.embedding))
                    }
                    let filtered = scored
                        .sorted { $0.1 > $1.1 }
                        .prefix(limit)
                        .map { $0.0 }
                    continuation.resume(returning: Array(filtered))
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func updateUsage(for items: [MemoryItem]) async throws {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    try self.updateUsageSync(for: items)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func pruneIfNeeded(maxItems: Int) async throws {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    try self.pruneIfNeededSync(maxItems: maxItems)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    public func allItemsCount() async throws -> Int {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    let count = try self.countSync()
                    continuation.resume(returning: count)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    // MARK: - Sync helpers

    private func storeSync(_ item: MemoryItem) throws {
        guard let db = db else {
            throw SQLiteMemoryError.connection("Database is not open")
        }

        let insertSQL = """
        INSERT OR REPLACE INTO memories (id, type, content, embedding, importance, last_used, created_at, source)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?);
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare insert statement")
        }
        defer { sqlite3_finalize(statement) }

        let timestamp = item.lastUsed.timeIntervalSince1970
        let created = item.createdAt.timeIntervalSince1970
        let embeddingData = data(from: item.embedding) as NSData

        sqlite3_bind_text(statement, 1, (item.id.uuidString as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 2, (item.type.rawValue as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 3, (item.content as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_blob(statement, 4, embeddingData.bytes, Int32(embeddingData.length), SQLITE_TRANSIENT)
        sqlite3_bind_double(statement, 5, Double(item.importance))
        sqlite3_bind_double(statement, 6, timestamp)
        sqlite3_bind_double(statement, 7, created)
        if let source = item.source {
            sqlite3_bind_text(statement, 8, (source as NSString).utf8String, -1, SQLITE_TRANSIENT)
        } else {
            sqlite3_bind_null(statement, 8)
        }

        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw SQLiteMemoryError.execution("Failed to insert memory item")
        }
    }

    private func loadAllMemoriesSync() throws -> [MemoryItem] {
        guard let db = db else {
            throw SQLiteMemoryError.connection("Database is not open")
        }

        let querySQL = """
        SELECT id, type, content, embedding, importance, last_used, created_at, source
        FROM memories;
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare select statement")
        }
        defer { sqlite3_finalize(statement) }

        var items: [MemoryItem] = []

        while sqlite3_step(statement) == SQLITE_ROW {
            guard
                let idCStr = sqlite3_column_text(statement, 0),
                let typeCStr = sqlite3_column_text(statement, 1),
                let contentCStr = sqlite3_column_text(statement, 2),
                let blobPointer = sqlite3_column_blob(statement, 3)
            else {
                continue
            }

            let idString = String(cString: idCStr)
            let typeString = String(cString: typeCStr)
            let content = String(cString: contentCStr)

            let blobSize = Int(sqlite3_column_bytes(statement, 3))
            let data = Data(bytes: blobPointer, count: blobSize)

            let importance = Float(sqlite3_column_double(statement, 4))
            let lastUsedValue = sqlite3_column_double(statement, 5)
            let createdAtValue = sqlite3_column_double(statement, 6)
            let sourceCStr = sqlite3_column_text(statement, 7)

            guard let uuid = UUID(uuidString: idString),
                  let memoryType = MemoryItem.MemoryType(rawValue: typeString)
            else {
                continue
            }

            let embedding = floats(from: data)
            let lastUsed = Date(timeIntervalSince1970: lastUsedValue)
            let createdAt = Date(timeIntervalSince1970: createdAtValue)
            let source = sourceCStr != nil ? String(cString: sourceCStr!) : nil

            let item = MemoryItem(
                id: uuid,
                type: memoryType,
                content: content,
                embedding: embedding,
                importance: importance,
                lastUsed: lastUsed,
                createdAt: createdAt,
                source: source
            )
            items.append(item)
        }

        return items
    }

    private func updateUsageSync(for items: [MemoryItem]) throws {
        guard let db = db else {
            throw SQLiteMemoryError.connection("Database is not open")
        }

        let updateSQL = "UPDATE memories SET last_used = ? WHERE id = ?;"
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, updateSQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare update statement")
        }
        defer { sqlite3_finalize(statement) }

        let now = Date().timeIntervalSince1970

        for item in items {
            sqlite3_reset(statement)
            sqlite3_clear_bindings(statement)

            sqlite3_bind_double(statement, 1, now)
            sqlite3_bind_text(statement, 2, (item.id.uuidString as NSString).utf8String, -1, SQLITE_TRANSIENT)

            guard sqlite3_step(statement) == SQLITE_DONE else {
                throw SQLiteMemoryError.execution("Failed to update memory usage")
            }
        }
    }

    private func pruneIfNeededSync(maxItems: Int) throws {
        let total = try countSync()
        guard total > maxItems else { return }

        guard let db = db else {
            throw SQLiteMemoryError.connection("Database is not open")
        }

        let querySQL = """
        SELECT id, importance, last_used
        FROM memories;
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare prune select statement")
        }
        defer { sqlite3_finalize(statement) }

        var rows: [(String, Float, Double)] = []
        while sqlite3_step(statement) == SQLITE_ROW {
            guard let idCStr = sqlite3_column_text(statement, 0) else { continue }
            let id = String(cString: idCStr)
            let importance = Float(sqlite3_column_double(statement, 1))
            let lastUsed = sqlite3_column_double(statement, 2)
            rows.append((id, importance, lastUsed))
        }

        let toDeleteCount = rows.count - maxItems
        guard toDeleteCount > 0 else { return }

        let sorted = rows.sorted { lhs, rhs in
            if lhs.1 == rhs.1 {
                return lhs.2 < rhs.2
            }
            return lhs.1 < rhs.1
        }

        let idsToDelete = sorted.prefix(toDeleteCount).map { $0.0 }

        let deleteSQL = "DELETE FROM memories WHERE id = ?;"
        var deleteStmt: OpaquePointer?
        guard sqlite3_prepare_v2(db, deleteSQL, -1, &deleteStmt, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare delete statement")
        }
        defer { sqlite3_finalize(deleteStmt) }

        for id in idsToDelete {
            sqlite3_reset(deleteStmt)
            sqlite3_clear_bindings(deleteStmt)
            sqlite3_bind_text(deleteStmt, 1, (id as NSString).utf8String, -1, SQLITE_TRANSIENT)
            guard sqlite3_step(deleteStmt) == SQLITE_DONE else {
                throw SQLiteMemoryError.execution("Failed to delete memory item")
            }
        }
    }

    private func countSync() throws -> Int {
        guard let db = db else {
            throw SQLiteMemoryError.connection("Database is not open")
        }

        let countSQL = "SELECT COUNT(*) FROM memories;"
        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, countSQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteMemoryError.preparation("Failed to prepare count statement")
        }
        defer { sqlite3_finalize(statement) }

        var result = 0
        if sqlite3_step(statement) == SQLITE_ROW {
            result = Int(sqlite3_column_int(statement, 0))
        }
        return result
    }
}

// MARK: - Helpers

private func data(from floats: [Float]) -> Data {
    var mutable = floats
    return mutable.withUnsafeBufferPointer { buffer in
        Data(buffer: buffer)
    }
}

private func floats(from data: Data) -> [Float] {
    let count = data.count / MemoryLayout<Float>.size
    return data.withUnsafeBytes { rawBuffer in
        guard let baseAddress = rawBuffer.bindMemory(to: Float.self).baseAddress else {
            return []
        }
        let buffer = UnsafeBufferPointer(start: baseAddress, count: count)
        return Array(buffer)
    }
}

private func cosineSimilarity(_ a: [Float], _ b: [Float]) -> Float {
    guard a.count == b.count, !a.isEmpty else { return 0 }

    var dot: Float = 0
    var normA: Float = 0
    var normB: Float = 0

    for i in 0..<a.count {
        let x = a[i]
        let y = b[i]
        dot += x * y
        normA += x * x
        normB += y * y
    }

    let denom = (normA.squareRoot() * normB.squareRoot())
    guard denom > 0 else { return 0 }
    return dot / denom
}

enum SQLiteMemoryError: Error {
    case connection(String)
    case preparation(String)
    case execution(String)
}


