#if Archive
    import File_System
    import File_System_Interface
    import Plist
    import Process
    import Process_Interface
    import Synchronization
    import Testing
    import Xcode_Archive
    import Xcode_Archive_Test_Support

    @Suite
    struct `Xcode.Archive Tests` {
        final class Seen: Sendable {
            // SAFETY: a Mutex, not an actor: the operations that write here are synchronous; no atomic holds a collection.
            let lines = Mutex<[Swift.String]>([])

            // SAFETY: a Mutex, not an actor: the operations that write here are synchronous; no atomic holds a collection.
            let written = Mutex<[Swift.String: [Byte]]>([:])
        }

        static func archive(_ seen: Seen, status: Process.Status = .exited(code: 0)) -> Xcode.Archive {
            .process(
                Process.Running { input in
                    let line = ([input.configuration.executable] + input.configuration.arguments).joined(separator: " ")
                    seen.lines.withLock { $0.append(line) }
                    return Process.Output(status: status, stdout: [], stderr: Swift.Array("** ARCHIVE FAILED **".utf8))
                },
                writing: File.System.Writing(
                    write: { input in seen.written.withLock { $0[input.path.string] = input.bytes } },
                    delete: { _ in },
                    copy: { _ in },
                    move: { _ in }
                )
            )
        }

        static let request = Xcode.Archive.Request(workspace: "/w/App.xcworkspace", scheme: "App", archive: "/o/App.xcarchive")

        static let unwritten = File.System.Writing(write: { _ in }, delete: { _ in }, copy: { _ in }, move: { _ in })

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
                seen.lines.withLock { $0 } == [
                    "xcodebuild archive -workspace \(workspace) -scheme App -configuration Release -destination generic/platform=iOS -derivedDataPath \(derived) -archivePath \(archive) -onlyUsePackageVersionsFromResolvedFile -disableAutomaticPackageResolution -quiet DEVELOPMENT_TEAM=TEAM000000"
                ]
            )
        }

        @Test
        func `an archive and an export sign in with the App Store Connect key they are handed`() throws {
            let lines = Mutex<[[Swift.String]]>([])
            let key: Path::Path = "/k/AuthKey_ID.p8"
            let archive = Xcode.Archive.process(
                Process.Running { input in
                    lines.withLock { $0.append(input.configuration.arguments) }
                    return Process.Output(status: .exited(code: 0), stdout: [], stderr: [])
                },
                writing: Self.unwritten,
                authentication: .init(key: key, id: "ID", issuer: "ISSUER")
            )
            try archive.build(Self.request)
            try archive.export("/o/App.xcarchive", to: "/o/export", as: .init(method: .appStoreConnect))
            let signed = [
                "-allowProvisioningUpdates", "-authenticationKeyPath", key.string, "-authenticationKeyID", "ID",
                "-authenticationKeyIssuerID", "ISSUER",
            ]
            #expect(lines.withLock { $0.map { Swift.Array($0.suffix(signed.count)) } } == [signed, signed])
        }

        @Test
        func `an export writes its options beside the export and names them`() throws {
            let seen = Seen()
            try Self.archive(seen).export("/o/App.xcarchive", to: "/o/export", as: .init(method: .developerID))
            let archive: Path::Path = "/o/App.xcarchive"
            let folder: Path::Path = "/o/export"
            let options = folder / ("ExportOptions.plist" as Path::Path)
            #expect(
                seen.lines.withLock { $0 } == [
                    "xcodebuild -exportArchive -archivePath \(archive) -exportOptionsPlist \(options) -exportPath \(folder) -allowProvisioningUpdates -quiet"
                ]
            )
            let written = try #require(seen.written.withLock { $0[options.string] })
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
            #expect(Swift.String(plist["destination"]) == "export")
            #expect(Swift.String(plist["signingStyle"]) == "automatic")
            #expect(Swift.Bool(plist["uploadSymbols"]) == true)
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

        @Test
        func `a failed archive keeps the last twenty lines, errors before output`() {
            let failing = Xcode.Archive.process(
                Process.Running { _ in
                    Process.Output(
                        status: .exited(code: 65),
                        stdout: Swift.Array((1...19).map { "out \($0)\n" }.joined().utf8),
                        stderr: Swift.Array("err 1\nerr 2\n".utf8)
                    )
                },
                writing: Self.unwritten
            )
            let said = (["err 2"] + (1...19).map { "out \($0)" }).joined(separator: "\n")
            #expect(throws: Xcode.Archive.Failure("xcodebuild could not archive App:\n\(said)")) {
                try failing.build(Self.request)
            }
        }

        @Test
        func `what was built is exported, and a refused export is not`() throws {
            let options = Xcode.Archive.Options(method: .developerID)
            #expect(try Xcode.Archive.Laws.exports(Self.request, to: "/o/export", with: Self.archive(Seen()), as: options))
            let refusing = Xcode.Archive.process(
                Process.Running { input in
                    let exporting = input.configuration.arguments.first == "-exportArchive"
                    return Process.Output(status: .exited(code: exporting ? 70 : 0), stdout: [], stderr: [])
                },
                writing: Self.unwritten
            )
            #expect(try !Xcode.Archive.Laws.exports(Self.request, to: "/o/export", with: refusing, as: options))
        }

        @Test
        func `a failed export names the archive`() {
            #expect(throws: Xcode.Archive.Failure("xcodebuild could not export \(Self.request.archive.string):\n** ARCHIVE FAILED **")) {
                try Self.archive(Seen(), status: .exited(code: 70)).export(Self.request.archive, to: "/o/export", as: .init(method: .developerID))
            }
        }

        @Test
        func `an xcodebuild that cannot start throws the reason`() {
            let absent = Xcode.Archive.process(
                Process.Running { _ throws(Process.Error) in throw .executableNotFound("xcodebuild") },
                writing: Self.unwritten
            )
            #expect(throws: Xcode.Archive.Failure("xcodebuild could not start: \(Process.Error.executableNotFound("xcodebuild"))")) {
                try absent.build(Self.request)
            }
        }

        @Test
        func `an export whose options cannot be written runs nothing`() {
            let seen = Seen()
            let file = "/o/export" / ("ExportOptions.plist" as Path::Path)
            let refusal = File.System.Write.Atomic.Error.destinationExists(path: file)
            let full = Xcode.Archive.process(
                Process.Running { input in
                    seen.lines.withLock { $0.append(input.configuration.executable) }
                    return Process.Output(status: .exited(code: 0), stdout: nil, stderr: nil)
                },
                writing: File.System.Writing(
                    write: { _ throws(File.System.Write.Atomic.Error) in throw refusal },
                    delete: { _ in },
                    copy: { _ in },
                    move: { _ in }
                )
            )
            #expect(throws: Xcode.Archive.Failure("the export options could not be written to \(file.string): \(refusal)")) {
                try full.export(Self.request.archive, to: "/o/export", as: .init(method: .developerID))
            }
            #expect(seen.lines.withLock { $0 }.isEmpty)
        }
    }
#endif
