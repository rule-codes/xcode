#if Archive
    public import Path
    internal import Product_Macro

    extension Xcode.Archive {
        @Memberwise
        public struct Request: Sendable, Equatable {
            public let workspace: Path::Path

            public let scheme: Swift.String

            @Default("Release")
            public let configuration: Swift.String

            @Default(nil)
            public let destination: Swift.String?

            @Default(nil)
            public let team: Swift.String?

            public let archive: Path::Path

            @Default(nil)
            public let derived: Path::Path?
        }
    }

    extension Xcode.Archive.Request {
        public var arguments: [Swift.String] {
            var arguments: [Swift.String] = []
            arguments.reserveCapacity(17)
            arguments += ["archive", "-workspace", workspace.string, "-scheme", scheme, "-configuration", configuration]
            if let destination { arguments += ["-destination", destination] }
            if let derived { arguments += ["-derivedDataPath", derived.string] }
            arguments += [
                "-archivePath", archive.string, "-onlyUsePackageVersionsFromResolvedFile", "-disableAutomaticPackageResolution", "-quiet",
            ]
            if let team { arguments += ["DEVELOPMENT_TEAM=\(team)"] }
            return arguments
        }
    }

    extension Xcode.Archive.Request: Swift.Hashable {}
#endif
