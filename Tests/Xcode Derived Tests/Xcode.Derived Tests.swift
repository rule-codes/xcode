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
            #expect(data?.folder.path.string == "/Users/sample/Library/Developer/Xcode/DerivedData/Sample-abc123")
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
            return try data.workspace().string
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

        private static func isRefused(_ record: String, in base: File.Path) -> Bool {
            do throws(any Swift.Error) {
                _ = try named(record, in: base)
                return false
            } catch {
                return error is Xcode.Derived.Error
            }
        }

        @Test
        func `a record that names no workspace is an error`() throws {
            try File.Directory.temporary { dir in
                let refused = Self.isRefused("<plist version=\"1.0\"><dict></dict></plist>", in: dir.path)
                #expect(refused)
            }
        }

        private static func write(_ record: String, into folder: File.Directory) throws {
            let manifest = folder[file: File.Path.Component(unchecked: "info.plist")]
            let bytes = record.utf8.map { Byte(bitPattern: $0) }
            try File(manifest.path).write.atomic(bytes.span)
        }
    }
#endif
