// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ExplainWordFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "ExplainWordFeature", targets: ["ExplainWordFeature"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI")
    ],
    targets: [
        .target(
            name: "ExplainWordFeature",
            dependencies: ["Domain", "DesignSystem", "SharedUI"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "ExplainWordFeatureTests", dependencies: ["ExplainWordFeature"])
    ],
    swiftLanguageModes: [.v6]
)
