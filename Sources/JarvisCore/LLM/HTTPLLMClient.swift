import Foundation

public struct HTTPLLMClient: LLMClientProtocol, LLMStreamingClientProtocol {
    private let baseURL: URL
    private let modelName: String
    private let timeout: TimeInterval
    private let logger: JarvisLogger

    public init(
        baseURL: URL,
        modelName: String,
        timeout: TimeInterval,
        logger: JarvisLogger
    ) {
        self.baseURL = baseURL
        self.modelName = modelName
        self.timeout = timeout
        self.logger = logger
    }

    public func complete(prompt: String) async throws -> LLMOutput {
        let requestBody = HTTPRequestBody(
            model: modelName,
            prompt: prompt,
            stream: nil
        )

        var request = URLRequest(
            url: baseURL.appendingPathComponent("/api/generate")
        )
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeout
        request.httpBody = try JSONEncoder().encode(requestBody)

        logger.debug("HTTPLLMClient: sending request to \(request.url?.absoluteString ?? "nil")")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw LLMClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            let body = String(data: data, encoding: .utf8) ?? ""
            logger.error("HTTPLLMClient: HTTP \(http.statusCode), body: \(body)")
            throw LLMClientError.httpStatus(code: http.statusCode)
        }

        let decoded = try JSONDecoder().decode(HTTPResponseBody.self, from: data)

        // предполагаем, что backend возвращает поле "text" или "response"
        let text = decoded.text ?? decoded.response ?? ""

        return LLMOutput(
            text: text,
            commands: [] // команды по-прежнему будем извлекать через CommandParser
        )
    }

    public func stream(prompt: String) async throws -> AsyncStream<String> {
        var request = URLRequest(
            url: baseURL.appendingPathComponent("/api/generate")
        )
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        request.timeoutInterval = timeout

        let requestBody = HTTPRequestBody(
            model: modelName,
            prompt: prompt,
            stream: true
        )
        request.httpBody = try JSONEncoder().encode(requestBody)

        logger.debug("HTTPLLMClient(stream): sending streaming request to \(request.url?.absoluteString ?? "nil")")

        let (bytes, response) = try await URLSession.shared.bytes(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw LLMClientError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            var bodyData = Data()
            for try await chunk in bytes {
                bodyData.append(chunk)
            }
            let body = String(data: bodyData, encoding: .utf8) ?? ""
            logger.error("HTTPLLMClient(stream): HTTP \(http.statusCode), body: \(body)")
            throw LLMClientError.httpStatus(code: http.statusCode)
        }

        // Проверим, что сервер действительно вернул event-stream.
        if let contentType = http.value(forHTTPHeaderField: "Content-Type"),
           contentType.contains("text/event-stream") == false {
            logger.error("HTTPLLMClient(stream): server does not return event-stream (Content-Type=\(contentType))")
            throw LLMClientError.invalidResponse
        }

        return AsyncStream { continuation in
            Task {
                do {
                    var buffer = ""
                    for try await line in bytes.lines {
                        if line.hasPrefix("data:") {
                            let payload = line.dropFirst("data:".count).trimmingCharacters(in: .whitespaces)
                            if payload == "[DONE]" {
                                break
                            }
                            continuation.yield(payload)
                        } else {
                            buffer += line
                        }
                    }
                    continuation.finish()
                } catch {
                    logger.error("HTTPLLMClient(stream): error while reading stream: \(error.localizedDescription)")
                    continuation.finish()
                }
            }
        }
    }
}

private struct HTTPRequestBody: Encodable {
    let model: String
    let prompt: String
    let stream: Bool?
    // по мере надобности можно добавить: temperature, max_tokens, etc.
}

private struct HTTPResponseBody: Decodable {
    let text: String?
    let response: String?
}

public enum LLMClientError: Error {
    case invalidResponse
    case httpStatus(code: Int)
}


