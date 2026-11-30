// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "FixSentenceFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "FixSentenceFeature", targets: ["FixSentenceFeature"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI")
    ],
    targets: [
        .target(
            name: "FixSentenceFeature",
            dependencies: ["Domain", "DesignSystem", "SharedUI"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "FixSentenceFeatureTests", dependencies: ["FixSentenceFeature"])
    ],
    swiftLanguageModes: [.v6]
)
