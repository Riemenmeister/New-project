// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AegisMobile",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "AegisMobile", targets: ["AegisMobile"])
    ],
    targets: [
        .target(
            name: "AegisMobile",
            resources: [
                .process("AegisMobile.xcstrings"),
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(name: "AegisMobileTests", dependencies: ["AegisMobile"])
    ]
)
