# STRUCTURE

## Root
- `Package.swift` – main SwiftPM manifest for `JarvisCore`, `JarvisMacApp`, `JarvisControlCenter`, `JarvisMobile` targets.
- `Sources/JarvisCore` – core engine (agents, memory, LLM, routing, device bridge, dynamic config).
- `JarvisMacApp` – macOS SwiftUI app shell over `JarvisCore`.
- `JarvisControlCenter` – macOS control center app with tabs for config, devices, memory and dev console.
- `JarvisMobile` – mobile platform modules and app shells.
- `docs/` – architecture and process documentation.

## JarvisCore
- `Agent/` – Agent Loop v1–v4, distributed supervisor, planner and execution engine.
- `DynamicConfig/` – config bundles v2, loader, store, CloudKit sync and runtime updater.
- `DeviceBridge/` – device identity, capabilities, state publisher, task inbox and bridge.
- `Memory/` – memory items, manager, extractor and SQLite-backed store.
- `LLM/` – streaming and non-streaming LLM clients, prompt builder and prompt streaming.
- `Commands/` – JarvisCommand, dispatcher, runners and pending commands.
- `Streaming/`, `Sync/`, `System/`, `UIAutomation/` – support services for context and automation.

## JarvisMobile
- `SharedCore/` – shared mobile logic: `MobileEnvironment`, `MobileVoiceEngine`, permissions, overlays, design system, onboarding.
- `SharedCore/SystemUI/` – overlay v3, quick actions, context panels, command mode.
- `SharedCore/DesignSystem/` – spacing, typography, colors, motion, haptics and building blocks.
- `SharedCore/UIFramework/` – components (blur, waveform, search field), overlay, Dynamic Island and AOD hooks.
- `iOS/` – iPhone app shell (`JarvisiOSApp`) wired to `MobileEnvironment` and overlays.
- `iPadOS/` – iPad app shell (`JarvisiPadApp`) with split-view shell.
- `WatchOS/` – watch app shell (`JarvisWatchApp`) and voice hooks.

## BuildApps
- `BuildApps/iOS/JarvisPackage` – local Swift package exposing `JarvisCore`, `JarvisMobileSharedCore`, `JarvisMobileIOS` as libraries.
- `BuildApps/iOS/JarvisApp` – standalone iOS Xcode project (`JarvisApp`) consuming the local package.

