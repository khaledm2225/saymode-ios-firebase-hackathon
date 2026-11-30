// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "SpeechKit",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "SpeechKit", targets: ["SpeechKit"])
    ],
    dependencies: [
        .package(path: "../Domain")
    ],
    targets: [
        .target(name: "SpeechKit", dependencies: ["Domain"]),
        .testTarget(name: "SpeechKitTests", dependencies: ["SpeechKit"])
    ],
    swiftLanguageModes: [.v6]
)
