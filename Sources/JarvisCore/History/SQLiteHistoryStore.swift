import Foundation
import SQLite3

public final class SQLiteHistoryStore: HistoryStoreProtocol {

    private let db: OpaquePointer?
    private let queue = DispatchQueue(label: "com.jarvis.history.sqlite")

    public init(dbURL: URL) throws {
        // Убедимся, что директория существует
        let directoryURL = dbURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true, attributes: nil)

        var connection: OpaquePointer?
        if sqlite3_open(dbURL.path, &connection) != SQLITE_OK {
            defer { if connection != nil { sqlite3_close(connection) } }
            throw SQLiteError.connection("Unable to open database at \(dbURL.path)")
        }
        self.db = connection

        // Создаём таблицу
        let createTableSQL = """
        CREATE TABLE IF NOT EXISTS messages (
            id TEXT PRIMARY KEY,
            role TEXT NOT NULL,
            text TEXT NOT NULL,
            timestamp REAL NOT NULL
        );
        """

        if sqlite3_exec(self.db, createTableSQL, nil, nil, nil) != SQLITE_OK {
            throw SQLiteError.execution("Unable to create messages table")
        }
    }

    deinit {
        if let db {
            sqlite3_close(db)
        }
    }

    public func append(message: JarvisMessage) async throws {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    try self.appendSync(message: message)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func appendSync(message: JarvisMessage) throws {
        guard let db = db else {
            throw SQLiteError.connection("Database is not open")
        }

        let insertSQL = "INSERT OR REPLACE INTO messages (id, role, text, timestamp) VALUES (?, ?, ?, ?);"
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, insertSQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteError.preparation("Failed to prepare insert statement")
        }
        defer { sqlite3_finalize(statement) }

        let timestamp = message.timestamp.timeIntervalSince1970

        sqlite3_bind_text(statement, 1, (message.id.uuidString as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 2, (message.role.rawValue as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_text(statement, 3, (message.text as NSString).utf8String, -1, SQLITE_TRANSIENT)
        sqlite3_bind_double(statement, 4, timestamp)

        guard sqlite3_step(statement) == SQLITE_DONE else {
            throw SQLiteError.execution("Failed to insert message")
        }
    }

    public func recentMessages(limit: Int) async throws -> [JarvisMessage] {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    let result = try self.recentMessagesSync(limit: limit)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    private func recentMessagesSync(limit: Int) throws -> [JarvisMessage] {
        guard let db = db else {
            throw SQLiteError.connection("Database is not open")
        }

        let querySQL = """
        SELECT id, role, text, timestamp
        FROM messages
        ORDER BY timestamp ASC
        LIMIT ?;
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, querySQL, -1, &statement, nil) == SQLITE_OK else {
            throw SQLiteError.preparation("Failed to prepare select statement")
        }
        defer { sqlite3_finalize(statement) }

        sqlite3_bind_int(statement, 1, Int32(limit))

        var messages: [JarvisMessage] = []

        while sqlite3_step(statement) == SQLITE_ROW {
            guard
                let idCStr = sqlite3_column_text(statement, 0),
                let roleCStr = sqlite3_column_text(statement, 1),
                let textCStr = sqlite3_column_text(statement, 2)
            else {
                continue
            }

            let idString = String(cString: idCStr)
            let roleString = String(cString: roleCStr)
            let text = String(cString: textCStr)
            let timestampValue = sqlite3_column_double(statement, 3)

            guard let uuid = UUID(uuidString: idString),
                  let role = JarvisMessage.Role(rawValue: roleString)
            else {
                continue
            }

            let date = Date(timeIntervalSince1970: timestampValue)

            let message = JarvisMessage(
                id: uuid,
                role: role,
                text: text,
                timestamp: date
            )
            messages.append(message)
        }

        return messages
    }
}

enum SQLiteError: Error {
    case connection(String)
    case preparation(String)
    case execution(String)
}


