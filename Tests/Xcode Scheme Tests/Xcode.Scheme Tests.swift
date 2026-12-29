#if Scheme
    import Foundation
    import Testing
    import Xcode_Scheme

    @Suite
    struct `Xcode.Scheme Tests` {
        @Test
        func `scheme serialization contains typed build and test entries`() throws {
            let reference = Xcode.Scheme.Reference(
                blueprint: "Workspace-Package",
                name: "Workspace-Package",
                container: "container:Application"
            )
            let scheme = Xcode.Scheme(
                build: [.init(reference: reference)],
                test: [.init(reference: reference, parallelizable: true)]
            )
            let xml = try scheme.xml
            #expect(xml.contains("BuildActionEntry"))
            #expect(xml.contains("TestableReference"))
            #expect(xml.contains(#"parallelizable="YES""#))
        }

        @Test
        func `no launch action is emitted, because xcodebuild segfaults on the stub`() throws {

            let reference = Xcode.Scheme.Reference(
                blueprint: "Workspace-Package",
                name: "Workspace-Package",
                container: "container:Application"
            )
            let xml = try Xcode.Scheme(
                build: [.init(reference: reference)],
                test: [.init(reference: reference)]
            ).xml

            #expect(!xml.contains("LaunchAction"))
            #expect(xml.contains("BuildAction"))
            #expect(xml.contains("TestAction"))
            #expect(xml.contains("ProfileAction"))
            #expect(xml.contains("AnalyzeAction"))
            #expect(xml.contains("ArchiveAction"))
            #expect(xml.contains(#"parallelizable="NO""#))
        }

        @Test
        func `a scheme name containing a slash is rejected before anything is written`() {
            let reference = Xcode.Scheme.Reference(
                blueprint: "Workspace-Package",
                name: "Workspace-Package",
                container: "container:Application"
            )
            let scheme = Xcode.Scheme(build: [.init(reference: reference)], test: [])
            #expect(throws: Xcode.Scheme.Error.path) {
                try scheme.write("../../escaped", to: "/nonexistent/Application.xcworkspace")
            }
            #expect(throws: Xcode.Scheme.Error.path) {
                try scheme.write("nested/scheme", to: "/nonexistent/Application.xcworkspace")
            }
        }

        static let scheme = Xcode.Scheme(
            build: [.init(reference: .init(blueprint: "App-Package", name: "App", container: "container:App"))],
            test: [
                .init(reference: .init(identifier: "second", blueprint: "Tests", name: "App Tests", container: "container:App"), skipped: true)
            ]
        )

        static func workspace(_ body: (URL) throws -> Void) throws {
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).xcworkspace")
            defer { try? FileManager.default.removeItem(at: folder) }
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try body(folder)
        }

        @Test
        func `a scheme is written among the shared schemes of its workspace`() throws {
            try Self.workspace { folder in
                try Self.scheme.write("App", to: folder.path)

                let file = folder.appendingPathComponent("xcshareddata/xcschemes/App.xcscheme")
                let xml = try Self.scheme.xml
                #expect(Swift.String(decoding: try Data(contentsOf: file), as: Swift.UTF8.self) == xml)
            }
        }

        @Test
        func `a name with a character that XML does not hold is refused`() {
            let reference = Xcode.Scheme.Reference(blueprint: "App", name: "\u{1}", container: "container:App")
            #expect(throws: Xcode.Scheme.Error.unrepresentableInXML) {
                try Xcode.Scheme(build: [.init(reference: reference)], test: []).xml
            }
        }

        @Test
        func `a workspace without a path is refused`() {
            #expect(throws: Xcode.Scheme.Error.path) {
                try Self.scheme.write("App", to: "")
            }
        }

        @Test
        func `a file in the place of the shared data is refused`() throws {
            try Self.workspace { folder in
                try Data().write(to: folder.appendingPathComponent("xcshareddata"))

                #expect(throws: Xcode.Scheme.Error.create) {
                    try Self.scheme.write("App", to: folder.path)
                }
            }
        }

        @Test
        func `a folder in the place of the scheme is refused`() throws {
            try Self.workspace { folder in
                try FileManager.default.createDirectory(
                    at: folder.appendingPathComponent("xcshareddata/xcschemes/App.xcscheme/kept"),
                    withIntermediateDirectories: true
                )

                #expect(throws: Xcode.Scheme.Error.write) {
                    try Self.scheme.write("App", to: folder.path)
                }
            }
        }

        @Test
        func `the text of a scheme holds each action and each reference`() throws {
            let xml = try Self.scheme.xml

            #expect(
                xml == """
                    <?xml version="1.0" encoding="UTF-8"?>
                    <Scheme LastUpgradeVersion="2650" version="1.7">
                      <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
                        <BuildActionEntries>
                          <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">
                            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="App-Package" BuildableName="App" BlueprintName="App" ReferencedContainer="container:App"/>
                          </BuildActionEntry>
                        </BuildActionEntries>
                      </BuildAction>
                      <TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES">
                        <Testables>
                          <TestableReference skipped="YES" parallelizable="NO">
                            <BuildableReference BuildableIdentifier="second" BlueprintIdentifier="Tests" BuildableName="App Tests" BlueprintName="App Tests" ReferencedContainer="container:App"/>
                          </TestableReference>
                        </Testables>
                      </TestAction>
                      <ProfileAction buildConfiguration="Release"/>
                      <AnalyzeAction buildConfiguration="Debug"/>
                      <ArchiveAction buildConfiguration="Release" revealArchiveInOrganizer="YES"/>
                    </Scheme>
                    """
            )
        }
    }
#endif
