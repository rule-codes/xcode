# xcode

Use this package when a tool generates or reads Xcode workspaces, or writes shared schemes into one, without Foundation.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/xcode", branch: "main")`
- `.product(name: "Xcode", package: "xcode")`
- `.product(name: "Xcode Workspace", package: "xcode")`, which needs `traits: ["Workspace"]` on the `.package` line
- `.product(name: "Xcode Scheme", package: "xcode")`, which needs `traits: ["Scheme"]` on the `.package` line
- `.product(name: "Xcode Archive", package: "xcode")`, which needs `traits: ["Archive"]` on the `.package` line
- `.product(name: "Xcode Release", package: "xcode")`, which needs `traits: ["Release"]` on the `.package` line

## Products

- `Xcode` (library)
- `Xcode Workspace` (library)
- `Xcode Scheme` (library)
- `Xcode Archive` (library)
- `Xcode Release` (library)

## Traits

- `Workspace`
- `Scheme`
- `Archive`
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
- `Xcode.Archive.Failure` (struct)
- `Xcode.Archive.Interface` (protocol)
- `Xcode.Archive.Method` (enum)
- `Xcode.Archive.Options` (struct)
- `Xcode.Archive.Request` (struct)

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
