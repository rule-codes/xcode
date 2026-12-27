# xcode

Use this package when a tool generates or reads Xcode workspaces, or writes shared schemes into one, without Foundation.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/xcode", branch: "main")`
- `.product(name: "Xcode", package: "xcode")`
- `.product(name: "Xcode Workspace", package: "xcode")`, which needs `traits: ["Workspace"]` on the `.package` line
- `.product(name: "Xcode Scheme", package: "xcode")`, which needs `traits: ["Scheme"]` on the `.package` line
- `.product(name: "Xcode Derived", package: "xcode")`, which needs `traits: ["Derived"]` on the `.package` line
- `.product(name: "Xcode Archive", package: "xcode")`, which needs `traits: ["Archive"]` on the `.package` line
- `.product(name: "Xcode Release", package: "xcode")`, which needs `traits: ["Release"]` on the `.package` line
- `.product(name: "Xcode Project", package: "xcode")`, which needs `traits: ["Project"]` on the `.package` line

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

Module `XML` here has the same name as the one of apple/swift-mmio, and no alias is known to build both into one app.

## Products

- `Xcode` (library)
- `Xcode Workspace` (library)
- `Xcode Scheme` (library)
- `Xcode Derived` (library)
- `Xcode Archive` (library)
- `Xcode Release` (library)
- `Xcode Project` (library)

## Traits

- `Workspace`
- `Scheme`
- `Derived`
- `Archive`
- `Project`
- `Release`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Xcode

- `Xcode` (enum)

### Xcode_Archive

- `Xcode.Archive` (struct)
- `Xcode.Archive.Authentication` (struct)
- `Xcode.Archive.Failure` (struct)
- `Xcode.Archive.Interface` (protocol)
- `Xcode.Archive.Method` (enum)
- `Xcode.Archive.Options` (struct)
- `Xcode.Archive.Request` (struct)

### Xcode_Project

- `Xcode.Project` (struct)
- `Xcode.Project.Error` (enum)
- `Xcode.Project.Target` (struct)

### Xcode_Scheme

- `Xcode.Scheme` (struct)
- `Xcode.Scheme.Build` (struct)
- `Xcode.Scheme.Error` (enum)
- `Xcode.Scheme.Reference` (struct)
- `Xcode.Scheme.Test` (struct)
- `Xcode.Scheme.Version` (struct)

### Xcode_Workspace

- `Xcode.Workspace` (struct)
- `Xcode.Workspace.Error` (enum)
- `Xcode.Workspace.Location` (struct)
- `Xcode.Workspace.Location.Path` (struct)
- `Xcode.Workspace.Location.Scheme` (enum)
- `Xcode.Workspace.Location.Scheme.Token` (struct)
- `Xcode.Workspace.Reference` (enum)
- `Xcode.Workspace.Reference.Group` (struct)
- `Xcode.Workspace.Version` (struct)

## Operations

### `Xcode.Archive`

- `build(_:)`
- `export(_:to:as:)`
