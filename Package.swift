// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "xcode",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Xcode", targets: ["Xcode"]),
        .library(name: "Xcode Workspace", targets: ["Xcode Workspace"]),
        .library(name: "Xcode Scheme", targets: ["Xcode Scheme"]),
    ],
    traits: [
        .trait(name: "Workspace", description: "Xcode Workspace: workspace documents, read from and written to disk"),
        .trait(name: "Scheme", description: "Xcode Scheme: shared schemes, written into a workspace"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/xml", branch: "main"),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
    ],
    targets: [
        .target(name: "Xcode"),
        .target(
            name: "Xcode Workspace",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "XML", package: "xml"),
                .product(name: "File System", package: "file-system"),
            ]
        ),
        .target(
            name: "Xcode Scheme",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "XML", package: "xml"),
                .product(name: "File System", package: "file-system"),
            ]
        ),
        .testTarget(
            name: "Xcode Workspace Tests",
            dependencies: [
                .target(name: "Xcode Workspace"),
                .product(name: "File System", package: "file-system"),
            ]
        ),
        .testTarget(
            name: "Xcode Scheme Tests",
            dependencies: [.target(name: "Xcode Scheme")]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
