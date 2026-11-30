// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "OnboardingFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "OnboardingFeature", targets: ["OnboardingFeature"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
        .package(path: "../SharedUI")
    ],
    targets: [
        .target(
            name: "OnboardingFeature",
            dependencies: ["Domain", "DesignSystem", "SharedUI"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "OnboardingFeatureTests", dependencies: ["OnboardingFeature"])
    ],
    swiftLanguageModes: [.v6]
)
