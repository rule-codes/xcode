#if Release
    import Release_App
    import Testing
    import Xcode_Archive
    import Xcode_Release

    @Suite
    struct `Release.App.Archive+Xcode.Archive Tests` {
        final class Seen: @unchecked Sendable {
            var requests: [Xcode.Archive.Request] = []

            var options: [Xcode.Archive.Options] = []
        }

        static func archive(_ seen: Seen) -> Release.App.Archive {
            .xcode(
                Xcode.Archive(
                    build: { input throws(Xcode.Archive.Failure) in seen.requests.append(input.request) },
                    export: { input throws(Xcode.Archive.Failure) in seen.options.append(input.options) }
                )
            )
        }

        @Test
        func `a platform becomes its generic destination`() throws {
            let seen = Seen()
            try Self.archive(seen).build(.init(workspace: "/w/App.xcworkspace", scheme: "App", platform: .iOS, team: "TEAM000000", archive: "/o/App.xcarchive"))
            #expect(seen.requests.map(\.destination) == ["generic/platform=iOS"])
            #expect(seen.requests.map(\.team) == ["TEAM000000"])
        }

        @Test
        func `each method becomes its export options`() throws {
            let seen = Seen()
            try Self.archive(seen).export("/o/App.xcarchive", as: .developerID, to: "/o/export")
            try Self.archive(seen).export("/o/App.xcarchive", as: .appStore(team: "TEAM000000"), to: "/o/export")
            #expect(seen.options == [.init(method: .developerID), .init(method: .appStoreConnect, team: "TEAM000000")])
        }
    }
#endif
