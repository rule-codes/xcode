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
    }
#endif
