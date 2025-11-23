import Foundation

public enum JarvisCommand {
    case openApp(bundleIdentifier: String)
    case searchFiles(query: String)
    case analyzeFile(path: String)
    case summarizeText(text: String)
    case clickUIElement(match: UIQuery)
    case inputText(match: UIQuery, value: String)
    case selectElement(match: UIQuery)
    case pressShortcut(key: String, flags: [String])
    case scroll(dy: Double)
    case hoverElement(match: UIQuery)
    // позже будем расширять

    public var description: String {
        switch self {
        case .openApp(let bundleIdentifier):
            return "Открыть приложение: \(bundleIdentifier)"
        case .searchFiles(let query):
            return "Поиск файлов по запросу: \(query)"
        case .analyzeFile(let path):
            return "Анализ файла по пути: \(path)"
        case .summarizeText:
            return "Суммаризация текста"
        case .clickUIElement(let query):
            return "Клик по UI-элементу (text=\(query.text ?? "nil"), role=\(query.role ?? "nil"))"
        case .inputText(let query, let value):
            return "Ввод текста '\(value)' в UI-элемент (text=\(query.text ?? "nil"), role=\(query.role ?? "nil"))"
        case .selectElement(let query):
            return "Выбор UI-элемента (text=\(query.text ?? "nil"), role=\(query.role ?? "nil"))"
        case .pressShortcut(let key, let flags):
            return "Нажатие горячей клавиши flags=\(flags.joined(separator: "+")), key=\(key)"
        case .scroll(let dy):
            return "Прокрутка экрана на dy=\(dy)"
        case .hoverElement(let query):
            return "Наведение на UI-элемент (text=\(query.text ?? "nil"), role=\(query.role ?? "nil"))"
        }
    }
}

