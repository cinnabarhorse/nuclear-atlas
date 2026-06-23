// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "NuclearSupplyAtlas",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "NuclearSupplyAtlas", targets: ["NuclearSupplyAtlasApp"]),
        .library(name: "CoreModels", targets: ["CoreModels"]),
        .library(name: "GraphStore", targets: ["GraphStore"]),
        .library(name: "GraphEngine", targets: ["GraphEngine"]),
        .library(name: "ImportPipeline", targets: ["ImportPipeline"]),
        .library(name: "Scoring", targets: ["Scoring"])
    ],
    dependencies: [
        .package(url: "https://github.com/groue/GRDB.swift.git", exact: "7.11.1")
    ],
    targets: [
        .target(name: "CoreModels", path: "Sources/CoreModels"),
        .target(name: "Utilities", dependencies: ["CoreModels"], path: "Sources/Utilities"),
        .target(name: "Scoring", dependencies: ["CoreModels"], path: "Sources/Scoring"),
        .target(name: "GraphEngine", dependencies: ["CoreModels", "Utilities"], path: "Sources/GraphEngine"),
        .target(name: "ImportPipeline", dependencies: ["CoreModels", "Scoring", "Utilities"], path: "Sources/ImportPipeline"),
        .target(
            name: "GraphStore",
            dependencies: [
                "CoreModels",
                "GraphEngine",
                "ImportPipeline",
                "Scoring",
                "Utilities",
                .product(name: "GRDB", package: "GRDB.swift")
            ],
            path: "Sources/GraphStore"
        ),
        .target(name: "DataSources", dependencies: ["CoreModels", "ImportPipeline", "Utilities"], path: "Sources/DataSources"),
        .target(
            name: "Views",
            dependencies: ["CoreModels", "DataSources", "GraphEngine", "GraphStore", "ImportPipeline", "Scoring", "Utilities"],
            path: "Sources/Views"
        ),
        .executableTarget(
            name: "NuclearSupplyAtlasApp",
            dependencies: ["CoreModels", "DataSources", "GraphStore", "Views"],
            path: "Sources/App"
        ),
        .testTarget(
            name: "CoreModelsTests",
            dependencies: ["CoreModels", "Utilities"],
            path: "Tests/CoreModelsTests"
        ),
        .testTarget(
            name: "GraphStoreTests",
            dependencies: ["CoreModels", "GraphEngine", "GraphStore", "ImportPipeline"],
            path: "Tests/GraphStoreTests"
        ),
        .testTarget(
            name: "GraphEngineTests",
            dependencies: ["CoreModels", "GraphEngine"],
            path: "Tests/GraphEngineTests"
        ),
        .testTarget(
            name: "ImportPipelineTests",
            dependencies: ["CoreModels", "ImportPipeline", "Utilities"],
            path: "Tests/ImportPipelineTests"
        ),
        .testTarget(
            name: "DataSourcesTests",
            dependencies: ["CoreModels", "DataSources", "ImportPipeline"],
            path: "Tests/DataSourcesTests"
        ),
        .testTarget(
            name: "ScoringTests",
            dependencies: ["CoreModels", "Scoring"],
            path: "Tests/ScoringTests"
        ),
        .testTarget(
            name: "ViewsTests",
            dependencies: ["CoreModels", "DataSources", "GraphStore", "Views"],
            path: "Tests/ViewsTests"
        )
    ]
)
