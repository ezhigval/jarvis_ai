// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "Jarvis",
    platforms: [
        .macOS(.v13),
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "JarvisCore",
            targets: ["JarvisCore"]
        ),
        .library(
            name: "JarvisMobileSharedCore",
            targets: ["JarvisMobile"]
        ),
        .library(
            name: "JarvisMobileIOSModule",
            targets: ["JarvisMobileIOSModule"]
        ),
        .executable(
            name: "JarvisMacApp",
            targets: ["JarvisMacApp"]
        ),
        .executable(
            name: "JarvisControlCenter",
            targets: ["JarvisControlCenter"]
        ),
        .executable(
            name: "JarvisiOS",
            targets: ["JarvisiOS"]
        ),
        .executable(
            name: "JarvisiPad",
            targets: ["JarvisiPad"]
        ),
        .executable(
            name: "JarvisWatch",
            targets: ["JarvisWatch"]
        )
    ],
    dependencies: [
        // External dependencies can be added here (e.g. local LLM backends) by the host project.
    ],
    targets: [
        .target(
            name: "JarvisCore",
            path: "Sources/JarvisCore"
        ),
        .target(
            name: "JarvisMobile",
            dependencies: [
                "JarvisCore"
            ],
            path: "JarvisMobile/SharedCore"
        ),
        .target(
            name: "JarvisMobileIOSModule",
            dependencies: [
                "JarvisCore",
                "JarvisMobile"
            ],
            path: "Sources/JarvisMobileIOSModule"
        ),
        .executableTarget(
            name: "JarvisMacApp",
            dependencies: [
                "JarvisCore",
                "JarvisMobile"
            ],
            path: "JarvisMacApp"
        ),
        .executableTarget(
            name: "JarvisControlCenter",
            dependencies: [
                "JarvisCore"
            ],
            path: "JarvisControlCenter"
        ),
        .executableTarget(
            name: "JarvisiOS",
            dependencies: [
                "JarvisCore",
                "JarvisMobile"
            ],
            path: "JarvisMobile/iOS"
        ),
        .executableTarget(
            name: "JarvisiPad",
            dependencies: [
                "JarvisCore",
                "JarvisMobile"
            ],
            path: "JarvisMobile/iPadOS"
        ),
        .executableTarget(
            name: "JarvisWatch",
            dependencies: [
                "JarvisCore",
                "JarvisMobile"
            ],
            path: "JarvisMobile/WatchOS"
        )
    ]
)


