#if Archive
    import File_System
    import File_System_Interface
    import Plist
    import Process
    import Process_Interface
    import Testing
    import Xcode_Archive

    @Suite
    struct `Xcode.Archive Tests` {
        final class Seen: @unchecked Sendable {
            var lines: [Swift.String] = []

            var written: [Swift.String: [Byte]] = [:]
        }

        static func archive(_ seen: Seen, status: Process.Status = .exited(code: 0)) -> Xcode.Archive {
            .process(
                Process.Running { input in
                    seen.lines.append(([input.configuration.executable] + input.configuration.arguments).joined(separator: " "))
                    return Process.Output(status: status, stdout: [], stderr: Swift.Array("** ARCHIVE FAILED **".utf8))
                },
                writing: File.System.Writing(
                    write: { input in seen.written[input.path.string] = input.bytes },
                    delete: { _ in },
                    copy: { _ in },
                    move: { _ in }
                )
            )
        }

        @Test
        func `an archive for the App Store names its destination, its folder and its team`() throws {
            let seen = Seen()
            try Self.archive(seen).build(
                .init(
                    workspace: "/w/App.xcworkspace",
                    scheme: "App",
                    destination: "generic/platform=iOS",
                    team: "TEAM000000",
                    archive: "/o/App.xcarchive",
                    derived: "/d"
                )
            )
            let workspace: Path::Path = "/w/App.xcworkspace"
            let derived: Path::Path = "/d"
            let archive: Path::Path = "/o/App.xcarchive"
            #expect(
                seen.lines == [
                    "xcodebuild archive -workspace \(workspace) -scheme App -configuration Release -destination generic/platform=iOS -derivedDataPath \(derived) -archivePath \(archive) -onlyUsePackageVersionsFromResolvedFile -disableAutomaticPackageResolution -quiet DEVELOPMENT_TEAM=TEAM000000"
                ]
            )
        }

        @Test
        func `an export writes its options beside the export and names them`() throws {
            let seen = Seen()
            try Self.archive(seen).export("/o/App.xcarchive", to: "/o/export", as: .init(method: .developerID))
            let archive: Path::Path = "/o/App.xcarchive"
            let folder: Path::Path = "/o/export"
            let options = folder / ("ExportOptions.plist" as Path::Path)
            #expect(
                seen.lines == [
                    "xcodebuild -exportArchive -archivePath \(archive) -exportOptionsPlist \(options) -exportPath \(folder) -allowProvisioningUpdates -quiet"
                ]
            )
            let written = try #require(seen.written[options.string])
            let plist = try Plist.parse(written.map(\.bitPattern))
            #expect(Swift.String(plist["method"]) == "developer-id")
            #expect(Swift.String(plist["teamID"]) == nil)
        }

        @Test
        func `App Store options name the team and keep the build number`() throws {
            let plist = try Plist.parse(try Xcode.Archive.Options(method: .appStoreConnect, team: "TEAM000000").plist().map(\.bitPattern))
            #expect(Swift.String(plist["method"]) == "app-store-connect")
            #expect(Swift.String(plist["teamID"]) == "TEAM000000")
            #expect(Swift.Bool(plist["manageAppVersionAndBuildNumber"]) == false)
        }

        @Test
        func `a failed archive with no output throws the refusal alone`() {
            let silent = Xcode.Archive.process(
                Process.Running { _ in Process.Output(status: .exited(code: 65), stdout: nil, stderr: nil) },
                writing: File.System.Writing(write: { _ in }, delete: { _ in }, copy: { _ in }, move: { _ in })
            )
            #expect(throws: Xcode.Archive.Failure("xcodebuild could not archive App")) {
                try silent.build(.init(workspace: "/w/App.xcworkspace", scheme: "App", archive: "/o/App.xcarchive"))
            }
        }

        @Test
        func `a failed archive throws what xcodebuild said`() {
            #expect(throws: Xcode.Archive.Failure("xcodebuild could not archive App:\n** ARCHIVE FAILED **")) {
                try Self.archive(Seen(), status: .exited(code: 65)).build(.init(workspace: "/w/App.xcworkspace", scheme: "App", archive: "/o/App.xcarchive"))
            }
        }
    }
#endif
