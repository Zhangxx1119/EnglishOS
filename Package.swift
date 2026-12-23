// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "EnglishOSKit",
    platforms: [.macOS(.v14)],
    products: [.library(name: "EnglishOSCore", targets: ["EnglishOSCore"])],
    dependencies: [
        .package(path: "Vendor/GRDB.swift")
    ],
    targets: [
        .target(name: "EnglishOSCore", dependencies: [
            .product(name: "GRDB", package: "GRDB.swift")
        ], resources: [
            .copy("Resources/StageLearning/stage_learning_content.json")
        ]),
        .testTarget(name: "EnglishOSCoreTests", dependencies: ["EnglishOSCore"])
    ],
    swiftLanguageModes: [.v5]
)
