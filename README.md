# Jarvis AI Assistant (Swift, Apple Platforms)

Jarvis — локальный мультиплатформенный AI-ассистент для macOS, iOS, iPadOS и watchOS. Он использует единый модуль `JarvisCore` (SwiftPM), агентный цикл v4, динамическую конфигурацию, распределённые устройства и нативный UI в стиле системных интерфейсов Apple.

## Модули

- **JarvisCore** (`Sources/JarvisCore`) — ядро:
  - Agent Loop v1–v4, Distributed Agent v3–v4.
  - Memory v2 (SQLite), CommandEngine v2, ActionRunners (UI/System/Files).
  - DynamicConfig v2 (CloudKit, подписанные бандлы), DeviceBridge v1.
  - LLM-интеграция (streaming/non-streaming), PromptBuilder.
- **JarvisMacApp** (`JarvisMacApp`) — macOS-приложение c чат-окном, голосом и DevConsole.
- **JarvisControlCenter** (`JarvisControlCenter`) — отдельное macOS-приложение для мониторинга:
  - Dynamic Config, устройств, памяти и Developer Events.
- **JarvisMobile** (`JarvisMobile`) — мобильная платформа:
  - `SharedCore` — `MobileEnvironment`, голосовой движок, Overlay v3, DesignSystem, Onboarding.
  - `iOS` / `iPadOS` / `WatchOS` — оболочки приложений для каждого устройства.
- **BuildApps** (`BuildApps/`) — инфраструктура для отдельных Xcode-проектов и локальных SwiftPM-пакетов (например, `BuildApps/iOS`).

## Сборка через SwiftPM

В корне:

```bash
cd jarvis-ai
swift build
```

Собираются таргеты:
- `JarvisCore` — библиотека.
- `JarvisMacApp` — macOS Chat-приложение.
- `JarvisControlCenter` — macOS Control Center.
- `JarvisiOS`, `JarvisiPad`, `JarvisWatch` — мобильные клиенты (через `JarvisMobile`).

## iOS-проект через Xcode (BuildApps/iOS)

Для интеграции в отдельный Xcode-проект используется структура:

- `BuildApps/iOS/JarvisPackage/Package.swift` — локальный SwiftPM-пакет c библиотеками:
  - `JarvisCore`
  - `JarvisMobileSharedCore` (как `JarvisMobile`)
  - `JarvisMobileIOS`
- `BuildApps/iOS/JarvisApp/` — Xcode-проект `JarvisApp` (SwiftUI, iOS 16.4).

Открытие и сборка:

1. Открыть `BuildApps/iOS/JarvisApp/JarvisApp.xcodeproj` в Xcode.
2. Добавить локальный Swift Package по пути `../JarvisPackage`.
3. Подключить продукты `JarvisCore`, `JarvisMobileSharedCore`, `JarvisMobileIOS` к таргету `JarvisApp`.
4. Собрать на устройстве / симуляторе (iOS 16.4+).

## Документация

Подробности архитектуры и процессов находятся в каталоге `docs/`:

- `docs/architecture.md` — архитектура ядра.
- `docs/vision.md` — видение и цели проекта.
- `docs/features.md` — функциональные модули.
- `docs/dev-rules.md` — правила разработки.
- `docs/PROJECT_HISTORY.md` — история этапов развития.
- `docs/STRUCTURE.md` — актуальная структура репозитория.

