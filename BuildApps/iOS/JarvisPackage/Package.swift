// swift-tools-version:5.9

import PackageDescription

let package = Package(
    name: "JarvisAppModules",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(name: "JarvisCore", type: .automatic, targets: ["JarvisCore"]),
        .library(name: "JarvisMobileSharedCore", type: .automatic, targets: ["JarvisMobile"]),
        .library(name: "JarvisMobileIOS", type: .automatic, targets: ["JarvisMobileIOS"])
    ],
    targets: [
        .target(
            name: "JarvisCore",
            path: "../../Sources/JarvisCore"
        ),
        .target(
            name: "JarvisMobile",
            dependencies: ["JarvisCore"],
            path: "../../JarvisMobile/SharedCore"
        ),
        .target(
            name: "JarvisMobileIOS",
            dependencies: ["JarvisCore", "JarvisMobile"],
            path: "../../JarvisMobile/iOS"
        )
    ]
)

