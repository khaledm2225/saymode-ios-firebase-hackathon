// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "SettingsFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "SettingsFeature", targets: ["SettingsFeature"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI")
    ],
    targets: [
        .target(
            name: "SettingsFeature",
            dependencies: ["Domain", "DesignSystem", "SharedUI"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "SettingsFeatureTests", dependencies: ["SettingsFeature"])
    ],
    swiftLanguageModes: [.v6]
)
