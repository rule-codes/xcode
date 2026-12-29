#if Derived
    import File_System
    import File_System_Test_Support
    import Testing
    import Xcode_Derived

    @Suite
    struct `Xcode.Derived Tests` {
        @Test(arguments: [
            "/Users/sample/Library/Developer/Xcode/DerivedData/Sample-abc123/Build/Products/Debug/Sample",
            "/Users/sample/Library/Developer/Xcode/DerivedData/Sample-abc123",
        ])
        func `a path inside derived data belongs to the folder of its project`(_ path: String) throws {
            let data = Xcode.Derived(containing: try File.Path(validating: path))
            #expect(data?.folder.path.portable == "/Users/sample/Library/Developer/Xcode/DerivedData/Sample-abc123")
        }

        @Test(arguments: [
            "/Users/sample/work/Sample/.build/debug/Sample",
            "/Users/sample/Library/Developer/Xcode/DerivedData/ModuleCache.noindex/x",
            "/Users/sample/Library/Developer/Xcode/DerivedData",
        ])
        func `a path outside a project's folder has none`(_ path: String) throws {
            #expect(Xcode.Derived(containing: try File.Path(validating: path)) == nil)
        }

        private static func named(_ record: String, in base: File.Path) throws -> String {
            let data = Xcode.Derived(folder: File.Directory(base))
            try write(record, into: data.folder)
            return try data.workspace().portable
        }

        @Test
        func `the record of the folder names its workspace`() throws {
            try File.Directory.temporary { dir in
                let found = try Self.named(
                    "<plist version=\"1.0\"><dict><key>WorkspacePath</key><string>/Users/sample/Sample.xcworkspace</string></dict></plist>",
                    in: dir.path
                )
                #expect(found == "/Users/sample/Sample.xcworkspace")
            }
        }

        private static func refusal(_ record: String?, in base: File.Path) throws -> Xcode.Derived.Error? {
            if let record { try write(record, into: File.Directory(base)) }
            do throws(Xcode.Derived.Error) {
                _ = try Xcode.Derived(folder: File.Directory(base)).workspace()
                return nil
            } catch {
                return error
            }
        }

        @Test(arguments: [
            "<plist version=\"1.0\"><dict></dict></plist>",
            "<plist version=\"1.0\"><dict><key>WorkspacePath</key><true/></dict></plist>",
            "<plist version=\"1.0\"><dict><key>WorkspacePath</key><string></string></dict></plist>",
        ])
        func `a record that names no workspace is an error`(_ record: String) throws {
            try File.Directory.temporary { dir in
                guard case .unnamed = try Self.refusal(record, in: dir.path) else {
                    Issue.record("the record names a workspace")
                    return
                }
            }
        }

        @Test
        func `a folder without a record is unreadable`() throws {
            try File.Directory.temporary { dir in
                guard case .unreadable(let error) = try Self.refusal(nil, in: dir.path) else {
                    Issue.record("the folder has a record")
                    return
                }
                #expect(error.isNotFound)
            }
        }

        @Test
        func `a record that is no property list is malformed`() throws {
            try File.Directory.temporary { dir in
                guard case .malformed = try Self.refusal("no property list", in: dir.path) else {
                    Issue.record("the record is a property list")
                    return
                }
            }
        }

        @Test
        func `the outermost folder of a project wins, with or without a closing slash`() throws {
            let inner = Xcode.Derived(containing: try File.Path(validating: "/DerivedData/A-1/DerivedData/B-2/x"))
            #expect(inner?.folder.path.portable == "/DerivedData/A-1")
            let closed = Xcode.Derived(containing: try File.Path(validating: "/DerivedData/A-1/"))
            #expect(closed?.folder.path.portable == "/DerivedData/A-1")
            let relative = Xcode.Derived(containing: try File.Path(validating: "DerivedData/A-1"))
            #expect(relative?.folder.path.portable == "DerivedData/A-1")
        }

        private static func write(_ record: String, into folder: File.Directory) throws {
            let manifest = folder[file: File.Path.Component(unchecked: "info.plist")]
            let bytes = record.utf8.map { Byte(bitPattern: $0) }
            try File(manifest.path).write.atomic(bytes.span)
        }
    }
#endif
