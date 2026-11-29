// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "FirebaseKit",
    platforms: [.iOS(.v27)],
    products: [
        .library(name: "FirebaseKit", targets: ["FirebaseKit"])
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "13.2.0")
    ],
    targets: [
        .target(
            name: "FirebaseKit",
            dependencies: [
                "Domain",
                .product(name: "FirebaseCore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAppCheck", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAILogic", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseRemoteConfig", package: "firebase-ios-sdk")
            ]
        ),
        .testTarget(name: "FirebaseKitTests", dependencies: ["FirebaseKit"])
    ],
    swiftLanguageModes: [.v6]
)
