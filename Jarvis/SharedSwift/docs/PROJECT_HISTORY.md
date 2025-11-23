# PROJECT_HISTORY

## 1. Initial bootstrap
- Created `JarvisCore` Swift package with core architecture, agents, memory, LLM integration and system context.
- Added `JarvisMacApp` as macOS chat shell over `JarvisCore`.

## 2. Agent Loop and Distributed Architecture
- Implemented Agent Loop v1–v4, TaskRouter v1–v2 and Distributed Agent v3–v4.
- Added DeviceBridge v1 for multi-device coordination and CloudKit-backed state.

## 3. Dynamic Config v1–v2
- Added `DynamicConfig` with CloudKit sync and signed config bundles.
- Introduced skills, routing, capabilities, agent parameters and overlayMode flags.

## 4. Mobile Platform
- Added `JarvisMobile/SharedCore` with `MobileEnvironment`, permissions, voice engine, overlays and UI framework.
- Created iOS, iPadOS and watchOS app shells wired to `JarvisCore` and `JarvisMobile`.

## 5. UI Foundation and Design System
- Implemented Overlay v2.1–v3, SystemOverlayV3, Jarvis Design System v3 and High-Level UI layers.
- Added gesture engine, quick actions, context panels and command mode.

## 6. Voice + Live Activities
- Implemented `MobileVoiceEngine` v1 with STT/TTS on iOS.
- Added Dynamic Island Live Activities v1 for voice and agent tasks.

## 7. BuildApps Infrastructure
- Added modular SwiftPM manifests and Xcode app projects under `BuildApps/` for iOS integration.

