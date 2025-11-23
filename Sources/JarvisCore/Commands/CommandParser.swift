import Foundation

public struct CommandParser {

    public init() {}

    public func parse(from llmText: String) -> [JarvisCommand] {
        // ищем секцию <COMMANDS> ... </COMMANDS>
        guard
            let start = llmText.range(of: "<COMMANDS>"),
            let end = llmText.range(of: "</COMMANDS>")
        else { return [] }

        let jsonText = String(llmText[start.upperBound ..< end.lowerBound])

        guard let data = jsonText.data(using: .utf8) else { return [] }

        do {
            let raw = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
            return raw?.compactMap { dict in
                parseCommand(dict)
            } ?? []
        } catch {
            return []
        }
    }

    /// Парсинг команд из чистого JSON-текста без тегов <COMMANDS>.
    public func parseCommands(from jsonText: String) -> [JarvisCommand] {
        guard let data = jsonText.data(using: .utf8) else { return [] }

        do {
            let raw = try JSONSerialization.jsonObject(with: data) as? [[String: Any]]
            return raw?.compactMap { dict in
                parseCommand(dict)
            } ?? []
        } catch {
            return []
        }
    }

    /// Парсинг массива команд из текста, содержащего блок <COMMANDS>...</COMMANDS>.
    public func parseCommandArray(from text: String) -> [JarvisCommand] {
        guard
            let start = text.range(of: "<COMMANDS>"),
            let end = text.range(of: "</COMMANDS>")
        else { return [] }

        let jsonText = String(text[start.upperBound ..< end.lowerBound])
        return parseCommands(from: jsonText)
    }

    public func parse(from dict: [String: AnyCodable]) -> JarvisCommand? {
        var raw: [String: Any] = [:]
        for (key, value) in dict {
            raw[key] = value.value
        }
        return parseCommand(raw)
    }

    private func parseCommand(_ dict: [String: Any]) -> JarvisCommand? {
        guard let type = dict["type"] as? String else { return nil }

        switch type {
        case "openApp":
            guard let id = dict["bundleIdentifier"] as? String else { return nil }
            return .openApp(bundleIdentifier: id)

        case "searchFiles":
            guard let q = dict["query"] as? String else { return nil }
            return .searchFiles(query: q)

        case "analyzeFile":
            guard let p = dict["path"] as? String else { return nil }
            return .analyzeFile(path: p)

        case "clickUIElement":
            let text = dict["text"] as? String
            let role = dict["role"] as? String
            let query = UIQuery(text: text, role: role)
            return .clickUIElement(match: query)

        case "inputText":
            guard
                let matchDict = dict["match"] as? [String: Any],
                let value = dict["value"] as? String
            else { return nil }
            let text = matchDict["text"] as? String
            let role = matchDict["role"] as? String
            let query = UIQuery(text: text, role: role)
            return .inputText(match: query, value: value)

        case "selectElement":
            guard let matchDict = dict["match"] as? [String: Any] else { return nil }
            let text = matchDict["text"] as? String
            let role = matchDict["role"] as? String
            let query = UIQuery(text: text, role: role)
            return .selectElement(match: query)

        case "pressShortcut":
            guard
                let key = dict["key"] as? String,
                let flags = dict["flags"] as? [String]
            else { return nil }
            return .pressShortcut(key: key, flags: flags)

        case "scroll":
            if let dy = dict["dy"] as? Double {
                return .scroll(dy: dy)
            } else if let dyNum = dict["dy"] as? NSNumber {
                return .scroll(dy: dyNum.doubleValue)
            } else {
                return nil
            }

        case "hoverElement":
            guard let matchDict = dict["match"] as? [String: Any] else { return nil }
            let text = matchDict["text"] as? String
            let role = matchDict["role"] as? String
            let query = UIQuery(text: text, role: role)
            return .hoverElement(match: query)

        default:
            return nil
        }
    }
}


