// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "AppFlow",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "AppFlow", targets: ["AppFlow"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI"),
        .package(path: "../ChatFeature"),
        .package(path: "../HomeFeature"),
        .package(path: "../SettingsFeature")
    ],
    targets: [
        .target(
            name: "AppFlow",
            dependencies: [
                "Domain",
                "DesignSystem",
                "SharedUI",
                "ChatFeature",
                "HomeFeature",
                "SettingsFeature"
            ],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "AppFlowTests", dependencies: ["AppFlow"])
    ],
    swiftLanguageModes: [.v6]
)
