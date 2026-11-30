// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ChatFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "ChatFeature", targets: ["ChatFeature"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI")
    ],
    targets: [
        .target(
            name: "ChatFeature",
            dependencies: ["Domain", "DesignSystem", "SharedUI"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "ChatFeatureTests", dependencies: ["ChatFeature"])
    ],
    swiftLanguageModes: [.v6]
)
