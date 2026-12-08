// swift-tools-version: 6.0

// ClasprSDK 1.1.0, a binary framework. Setup: README.md.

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
            url: "https://github.com/claspr/claspr-ios-sdk/releases/download/1.1.0/ClasprSDK.xcframework.zip",
            checksum: "ea5ec867b76b0d750ff7ae4ca90390502344c615b042f841ec63d4117d5bfadb"
        ),
    ]
)
