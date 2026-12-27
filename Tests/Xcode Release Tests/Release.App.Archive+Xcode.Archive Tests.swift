#if Release
    import Release_App
    import Synchronization
    import Testing
    import Xcode_Archive
    import Xcode_Release

    @Suite
    struct `Release.App.Archive+Xcode.Archive Tests` {
        final class Seen: Sendable {
            // SAFETY: a Mutex, not an actor: the operations that write here are synchronous; no atomic holds a collection.
            let requests = Mutex<[Xcode.Archive.Request]>([])

            // SAFETY: a Mutex, not an actor: the operations that write here are synchronous; no atomic holds a collection.
            let options = Mutex<[Xcode.Archive.Options]>([])
        }

        static func archive(_ seen: Seen) -> Release.App.Archive {
            .xcode(
                Xcode.Archive(
                    build: { input throws(Xcode.Archive.Failure) in seen.requests.withLock { $0.append(input.request) } },
                    export: { input throws(Xcode.Archive.Failure) in seen.options.withLock { $0.append(input.options) } }
                )
            )
        }

        @Test
        func `a platform becomes its generic destination`() throws {
            let seen = Seen()
            try Self.archive(seen).build(.init(workspace: "/w/App.xcworkspace", scheme: "App", platform: .iOS, team: "TEAM000000", archive: "/o/App.xcarchive"))
            #expect(seen.requests.withLock { $0.map(\.destination) } == ["generic/platform=iOS"])
            #expect(seen.requests.withLock { $0.map(\.team) } == ["TEAM000000"])
        }

        @Test
        func `each method becomes its export options`() throws {
            let seen = Seen()
            try Self.archive(seen).export("/o/App.xcarchive", as: .developerID, to: "/o/export")
            try Self.archive(seen).export("/o/App.xcarchive", as: .appStore(team: "TEAM000000"), to: "/o/export")
            #expect(seen.options.withLock { $0 } == [.init(method: .developerID), .init(method: .appStoreConnect, team: "TEAM000000")])
        }

        @Test
        func `a refusal of xcodebuild is the refusal of the release`() {
            let failing = Release.App.Archive.xcode(
                Xcode.Archive(
                    build: { _ throws(Xcode.Archive.Failure) in throw .init("no archive") },
                    export: { _ throws(Xcode.Archive.Failure) in throw .init("no export") }
                )
            )
            #expect(throws: Release.App.Failure("no archive")) {
                try failing.build(.init(workspace: "/w/App.xcworkspace", scheme: "App", platform: .iOS, team: "TEAM000000", archive: "/o/App.xcarchive"))
            }
            #expect(throws: Release.App.Failure("no export")) {
                try failing.export("/o/App.xcarchive", as: .developerID, to: "/o/export")
            }
        }
    }
#endif
