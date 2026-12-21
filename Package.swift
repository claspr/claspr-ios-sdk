// swift-tools-version: 6.0

// ClasprSDK 1.2.0, a binary framework. Setup: README.md.

import PackageDescription

let package = Package(
    name: "ClasprSDK",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ClasprSDK", targets: ["ClasprSDK"]),
    ],
    targets: [
        .binaryTarget(
            name: "ClasprSDK",
            url: "https://github.com/claspr/claspr-ios-sdk/releases/download/1.2.0/ClasprSDK.xcframework.zip",
            checksum: "29088aa10209da9787a824acaea6103bfa51af4aed019d8b97ee786786b9743b"
        ),
    ]
)
