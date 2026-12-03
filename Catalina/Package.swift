// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "TranslatorCatalina",
    platforms: [.macOS(.v10_15)],
    products: [
        .library(name: "TranslatorCoreCatalina", targets: ["TranslatorCoreCatalina"]),
        .executable(name: "TranslatorCatalinaApp", targets: ["TranslatorCatalinaApp"])
    ],
    targets: [
        .target(name: "TranslatorCoreCatalina"),
        .target(name: "TranslatorCatalinaApp", dependencies: ["TranslatorCoreCatalina"]),
        .testTarget(name: "TranslatorCoreCatalinaTests", dependencies: ["TranslatorCoreCatalina"])
    ]
)
