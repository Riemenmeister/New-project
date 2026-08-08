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
            exclude: [
                "AegisAppView.swift",
                "AegisImportStore.swift",
                "AegisMobileApp.swift",
                "AriaChatStore.swift",
                "AriaChatView.swift",
                "DashboardView.swift",
                "ImportView.swift",
                "Models.swift",
                "NodeRPGView.swift",
                "PreviewFixtures.swift",
                "SettingsView.swift"
            ],
            resources: [
                .process("AegisMobile.xcstrings"),
                .process("PrivacyInfo.xcprivacy")
            ]
        ),
        .testTarget(name: "AegisMobileTests", dependencies: ["AegisMobile"])
    ]
)
