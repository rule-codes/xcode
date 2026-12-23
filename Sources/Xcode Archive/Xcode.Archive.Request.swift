#if Archive
    public import Path

    extension Xcode.Archive {
        public struct Request: Sendable, Equatable {
            public let workspace: Path::Path

            public let scheme: Swift.String

            public let configuration: Swift.String

            public let destination: Swift.String?

            public let team: Swift.String?

            public let archive: Path::Path

            public let derived: Path::Path?

            public init(
                workspace: Path::Path,
                scheme: Swift.String,
                configuration: Swift.String = "Release",
                destination: Swift.String? = nil,
                team: Swift.String? = nil,
                archive: Path::Path,
                derived: Path::Path? = nil
            ) {
                self.workspace = workspace
                self.scheme = scheme
                self.configuration = configuration
                self.destination = destination
                self.team = team
                self.archive = archive
                self.derived = derived
            }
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
