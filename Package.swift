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
        .library(name: "Xcode Derived", targets: ["Xcode Derived"]),
        .library(name: "Xcode Archive", targets: ["Xcode Archive"]),
        .library(name: "Xcode Archive Test Support", targets: ["Xcode Archive Test Support"]),
        .library(name: "Xcode Release", targets: ["Xcode Release"]),
        .library(name: "Xcode Project", targets: ["Xcode Project"]),
    ],
    traits: [
        .trait(name: "Workspace", description: "Xcode Workspace: workspace documents, read from and written to disk"),
        .trait(name: "Scheme", description: "Xcode Scheme: shared schemes, written into a workspace"),
        .trait(name: "Derived", description: "Xcode Derived: the DerivedData folder a path belongs to, and the workspace it names"),
        .trait(name: "Archive", description: "Xcode Archive: an app archived and exported by xcodebuild, over a process and a file system it is handed"),
        .trait(name: "Project", description: "Xcode Project: a project's targets, build settings and linked package products, read from project.xcproj"),
        .trait(
            name: "Release",
            description: "Xcode Release: the archive contract of release's app release, answered by Xcode Archive",
            enabledTraits: ["Archive", "Project"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/xml", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/file-system",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["Archive"]))]
        ),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/path", branch: "main"),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/plist", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9923", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/process",
            branch: "main",
            traits: [.trait(name: "Interface", condition: .when(traits: ["Archive"]))]
        ),
        .package(
            url: "https://github.com/rule-codes/release",
            branch: "main",
            traits: [.trait(name: "App", condition: .when(traits: ["Release"]))]
        ),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: [.trait(name: "Macro", condition: .when(traits: ["Archive"]))]),
    ],
    targets: [
        .target(name: "Xcode"),
        .target(
            name: "Xcode Workspace",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "XML", package: "xml", condition: .when(traits: ["Workspace"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Workspace"])),
            ]
        ),
        .target(
            name: "Xcode Scheme",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "XML", package: "xml", condition: .when(traits: ["Scheme"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Scheme"])),
            ]
        ),
        .target(
            name: "Xcode Derived",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Derived"])),
                .product(name: "Plist", package: "plist", condition: .when(traits: ["Derived"])),
            ]
        ),
        .target(
            name: "Xcode Archive",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "File System", package: "file-system"),
                .product(name: "File System Interface", package: "file-system"),
                .product(name: "Interface", package: "interface"),
                .product(name: "Path", package: "path"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Plist", package: "plist"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Interface", package: "process"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Xcode Project",
            dependencies: [
                .target(name: "Xcode"),
                .product(name: "Byte", package: "byte"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
            ]
        ),
        .target(
            name: "Xcode Release",
            dependencies: [
                .target(name: "Xcode Archive"),
                .target(name: "Xcode Project"),
                .product(name: "Byte", package: "byte", condition: .when(traits: ["Release"])),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "File System Interface", package: "file-system", condition: .when(traits: ["Release"])),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
            ]
        ),
        .target(
            name: "Xcode Archive Test Support",
            dependencies: [
                .target(name: "Xcode Archive")
            ]
        ),
        .testTarget(
            name: "Xcode Workspace Tests",
            dependencies: [
                .target(name: "Xcode Workspace"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Workspace"])),
                .product(name: "IETF RFC 9923", package: "ietf-rfc-9923", condition: .when(traits: ["Workspace"])),
            ]
        ),
        .testTarget(
            name: "Xcode Scheme Tests",
            dependencies: [.target(name: "Xcode Scheme")]
        ),
        .testTarget(
            name: "Xcode Derived Tests",
            dependencies: [
                .target(name: "Xcode Derived"),
                .product(name: "File System", package: "file-system", condition: .when(traits: ["Derived"])),
                .product(name: "File System Test Support", package: "file-system", condition: .when(traits: ["Derived"])),
            ]
        ),
        .testTarget(
            name: "Xcode Archive Tests",
            dependencies: [
                .target(name: "Xcode Archive"),
                .target(name: "Xcode Archive Test Support"),
                .product(name: "File System", package: "file-system"),
                .product(name: "File System Interface", package: "file-system"),
                .product(name: "Process", package: "process"),
                .product(name: "Process Interface", package: "process"),
                .product(name: "Plist", package: "plist"),
            ]
        ),
        .testTarget(
            name: "Xcode Project Tests",
            dependencies: [.target(name: "Xcode Project")]
        ),
        .testTarget(
            name: "Xcode Release Tests",
            dependencies: [
                .target(name: "Xcode Archive"),
                .target(name: "Xcode Release"),
                .product(name: "Release App", package: "release", condition: .when(traits: ["Release"])),
            ]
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
