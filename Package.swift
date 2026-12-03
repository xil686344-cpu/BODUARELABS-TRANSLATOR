// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Translator",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "TranslatorCore", targets: ["TranslatorCore"]),
        .library(name: "TranslatorEngines", targets: ["TranslatorEngines"]),
        .executable(name: "TranslatorApp", targets: ["TranslatorApp"])
    ],
    targets: [
        .target(name: "TranslatorCore"),
        .target(
            name: "TranslatorEngines",
            dependencies: ["TranslatorCore"]
        ),
        .executableTarget(
            name: "TranslatorApp",
            dependencies: ["TranslatorCore", "TranslatorEngines"]
        ),
        .testTarget(
            name: "TranslatorCoreTests",
            dependencies: ["TranslatorCore"]
        ),
        .testTarget(
            name: "TranslatorEnginesTests",
            dependencies: ["TranslatorEngines", "TranslatorCore"]
        ),
        .testTarget(
            name: "TranslatorAppTests",
            dependencies: ["TranslatorApp", "TranslatorCore", "TranslatorEngines"]
        )
    ]
)
