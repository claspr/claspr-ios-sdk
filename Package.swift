// swift-tools-version: 6.0

// ClasprSDK 1.1.1, a binary framework. Setup: README.md.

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
            url: "https://github.com/claspr/claspr-ios-sdk/releases/download/1.1.1/ClasprSDK.xcframework.zip",
            checksum: "bb8692d9418b5c9657360100e75078f1ba212ec6079f437e0c910e3afc0d5049"
        ),
    ]
)
