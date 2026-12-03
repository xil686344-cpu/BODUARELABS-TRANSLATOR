// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Translator",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "TranslatorCore", targets: ["TranslatorCore"]),
        .executable(name: "TranslatorApp", targets: ["TranslatorApp"])
    ],
    targets: [
        .target(name: "TranslatorCore"),
        .executableTarget(
            name: "TranslatorApp",
            dependencies: ["TranslatorCore"]
        ),
        .testTarget(
            name: "TranslatorCoreTests",
            dependencies: ["TranslatorCore"]
        )
    ]
)
