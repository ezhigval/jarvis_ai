// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "Jarvis",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        // Core engine & shared logic
        .library(
            name: "JarvisCore",
            targets: ["JarvisCore"]
        ),
        // Shared UI/UX and design system for all mobile clients
        .library(
            name: "JarvisSharedCore",
            targets: ["JarvisSharedCore"]
        ),
        // Mobile environment layer: environment, voice, overlay, onboarding, system UI
        .library(
            name: "JarvisMobileEnv",
            targets: ["JarvisMobileEnv"]
        )
    ],
    dependencies: [
        // External dependencies can be added here (e.g. local LLM backends) by the host project.
    ],
    targets: [
        // Core Swift package with all non-UI / non-platform specific logic
        .target(
            name: "JarvisCore",
            path: "Sources/JarvisCore"
        ),

        // Shared mobile UI toolkit (design tokens, components, base UI framework pieces)
        .target(
            name: "JarvisSharedCore",
            dependencies: [
                "JarvisCore"
            ],
            path: "JarvisMobile/SharedCore",
            sources: [
                "DesignSystem",
                "UIFramework/Components"
            ]
        ),

        // Mobile environment layer: integrates core with iOS/iPadOS/watchOS UI, voice, overlay, onboarding
        .target(
            name: "JarvisMobileEnv",
            dependencies: [
                "JarvisCore",
                "JarvisSharedCore"
            ],
            path: "JarvisMobile/SharedCore",
            sources: [
                "DynamicIsland",
                "HighLevelUI",
                "MobileAgentHooks",
                "MobileEnvironment",
                "MobileLLMClient",
                "MobilePermissions",
                "MobileUIAutomation",
                "MobileVoiceEngine",
                "Onboarding",
                "SystemUI",
                "UIFramework/AOD",
                "UIFramework/DynamicIsland",
                "UIFramework/Overlay",
                "UIFramework/Voice"
            ]
        )
    ]
)


