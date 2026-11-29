// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "Features",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "Features", targets: ["Features"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "Features",
            dependencies: ["Domain", "DesignSystem"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "FeaturesTests", dependencies: ["Features"])
    ],
    swiftLanguageModes: [.v6]
)
