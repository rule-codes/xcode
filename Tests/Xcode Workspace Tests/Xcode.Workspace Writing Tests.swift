#if Workspace
    import File_System
    import Foundation
    import Testing
    import Xcode_Workspace

    @Suite
    struct `Xcode.Workspace Writing Tests` {
        @Test
        func `a written workspace reads back as it was`() throws {
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).xcworkspace")
            defer { try? FileManager.default.removeItem(at: folder) }
            let directory = try File.Directory(validating: folder.path)
            let workspace = try Xcode.Workspace.parse(
                #"<Workspace version="1.0"><FileRef location="group:App.xcodeproj"></FileRef></Workspace>"#
            )

            try workspace.write(to: directory)

            #expect(try Xcode.Workspace.read(from: directory) == workspace)
        }

        @Test
        func `the text of a workspace holds its files and its groups`() throws {
            let workspace = Xcode.Workspace(references: [
                .file(.init(scheme: .group, path: "First")),
                .group(
                    .init(name: "Nested", location: .init(scheme: .container, path: ""), references: [.file(.init(scheme: .absolute, path: "/Second"))])
                ),
            ])

            let xml = try workspace.xml

            #expect(
                xml == """
                    <?xml version="1.0" encoding="UTF-8"?>
                    <Workspace version="1.0">
                      <FileRef location="group:First"/>
                      <Group location="container:" name="Nested">
                        <FileRef location="absolute:/Second"/>
                      </Group>
                    </Workspace>
                    """
            )
        }

        @Test
        func `a file in the place of the bundle is refused`() throws {
            let file = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).xcworkspace")
            defer { try? FileManager.default.removeItem(at: file) }
            try Data().write(to: file)
            let directory = try File.Directory(validating: file.path)

            #expect(throws: Xcode.Workspace.Error.create) {
                try Xcode.Workspace(references: []).write(to: directory)
            }
        }

        @Test
        func `a folder in the place of the contents is refused`() throws {
            let folder = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).xcworkspace")
            defer { try? FileManager.default.removeItem(at: folder) }
            try FileManager.default.createDirectory(
                at: folder.appendingPathComponent("contents.xcworkspacedata/kept"),
                withIntermediateDirectories: true
            )
            let directory = try File.Directory(validating: folder.path)

            #expect(throws: Xcode.Workspace.Error.write) {
                try Xcode.Workspace(references: []).write(to: directory)
            }
            #expect(throws: Xcode.Workspace.Error.invalidBundle) {
                try Xcode.Workspace.read(from: directory)
            }
        }

        #if os(Linux)
            @Test
            func `contents that no one may read are refused`() throws {
                let folder = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).xcworkspace")
                defer { try? FileManager.default.removeItem(at: folder) }
                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
                try FileManager.default.createSymbolicLink(
                    atPath: folder.appendingPathComponent("contents.xcworkspacedata").path,
                    withDestinationPath: "/proc/sys/vm/drop_caches"
                )
                let directory = try File.Directory(validating: folder.path)

                #expect(throws: Xcode.Workspace.Error.read) {
                    try Xcode.Workspace.read(from: directory)
                }
            }
        #endif
    }
#endif
