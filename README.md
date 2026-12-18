# xcode

Use this package when a tool generates or reads Xcode workspaces, or writes shared schemes into one, without Foundation.

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/xcode", branch: "main")`
- `.product(name: "Xcode", package: "xcode")`
- `.product(name: "Xcode Workspace", package: "xcode")`
- `.product(name: "Xcode Scheme", package: "xcode")`
- `.product(name: "Xcode Archive", package: "xcode")`
- `.product(name: "Xcode Release", package: "xcode")`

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

### Xcode_Scheme

- `Xcode.Scheme` (struct)
- `Xcode.Scheme.Build` (struct)
- `Xcode.Scheme.Error` (enum)
- `Xcode.Scheme.Reference` (struct)
- `Xcode.Scheme.Test` (struct)

### Xcode_Workspace

- `Xcode.Workspace` (struct)
- `Xcode.Workspace.Error` (enum)
- `Xcode.Workspace.Location` (struct)
- `Xcode.Workspace.Location.Scheme` (enum)
- `Xcode.Workspace.Location.Scheme.Token` (struct)
- `Xcode.Workspace.Reference` (enum)
- `Xcode.Workspace.Reference.Group` (struct)

## Operations

### `Xcode.Archive`

- `build(_:)`
- `export(_:to:as:)`

## Laws

- `Xcode.Workspace.write(to:)` takes the `.xcworkspace` directory, creates it and any missing parents, and replaces `contents.xcworkspacedata` atomically. `Xcode.Workspace.read(from:)` takes the same directory and fails when that file isn't there.
- The output is indented XML 1.0 with a UTF-8 declaration, and attribute values are XML-escaped, so `&` is written as `&amp;`. Parsing that output gives back an equal workspace. The bytes of a hand-edited file are not preserved.
- Parsing is strict. The root must be `Workspace` with only a non-empty `version` attribute. A `FileRef` must have only a `location` attribute and no children. A `Group` must have only `location` and a non-empty `name`. Any other element, or any extra or missing attribute, fails the parse.
- Parsing keeps the order and nesting of references. A location scheme the package doesn't know, such as `future:`, is kept rather than refused.
- `Xcode.Scheme.write(_:to:)` takes the workspace directory and a scheme name, creates `xcshareddata/xcschemes` inside it, and replaces the `.xcscheme` file of that name atomically.
- A scheme has no launch action, because xcodebuild crashes on a stub one. Testing and analysis use Debug, profiling and archiving use Release, and every build entry is built for testing, running, profiling, archiving and analysing. A test entry is parallelizable only when you say so.
- With the trait `Archive`, `Xcode.Archive` is the contract to archive and export an app: `build(_:)` runs `xcodebuild archive` with the workspace, scheme, configuration (Release by default), the destination, derived data folder and team where the request names them, only the package versions in the resolved file, and no automatic package resolution. `Xcode.Archive.process(_:writing:)` answers it through a `Process.Running` and a `File.System.Writing`.
- `export(_:to:as:)` writes `ExportOptions.plist` into the export folder and runs `xcodebuild -exportArchive` with it and `-allowProvisioningUpdates`. Developer ID options hold the method `developer-id`; App Store Connect options also hold the team, the destination `export`, automatic signing, the upload of symbols, and keep the build number as it is.
- A failed archive or export throws `Xcode.Archive.Failure` with the last lines xcodebuild wrote.
- With the trait `Release`, `Release.App.Archive.xcode(_:)` in the product `Xcode Release` answers the archive contract of rule-codes/release: a platform becomes its generic destination, `developerID` the Developer ID options and `appStore(team:)` the App Store Connect options of that team.
