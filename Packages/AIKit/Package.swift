// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "AIKit",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "AIKit", targets: ["AIKit"])
    ],
    dependencies: [
        .package(path: "../Domain")
    ],
    targets: [
        .target(name: "AIKit", dependencies: ["Domain"]),
        .testTarget(name: "AIKitTests", dependencies: ["AIKit"])
    ],
    swiftLanguageModes: [.v6]
)
