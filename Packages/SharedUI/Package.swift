// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "SharedUI",
    defaultLocalization: "en",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "SharedUI", targets: ["SharedUI"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "SharedUI",
            dependencies: ["Domain", "DesignSystem"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "SharedUITests", dependencies: ["SharedUI"])
    ],
    swiftLanguageModes: [.v6]
)
