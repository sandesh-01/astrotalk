// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "AstroTalk",
    platforms: [.iOS(.v17)],
    products: [
        .executable(name: "AstroTalk", targets: ["AstroTalk"])
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.0.0")
    ],
    targets: [
        .executableTarget(
            name: "AstroTalk",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk")
            ],
            path: "Sources"
        )
    ]
)