#if Workspace
    import Foundation

    enum WorkspaceFixture {

        /// Writes the recorded workspace into a fresh temporary `.xcworkspace` directory.
        static func institute() -> (directory: Swift.String, byteCount: Int, fnv1a64: UInt64)? {
            let directory = FileManager.default.temporaryDirectory
                .appendingPathComponent("xcode-workspace-fixture-\(UUID().uuidString)")
                .appendingPathComponent("institute interim.xcworkspace")
            let data = Data(instituteContents.utf8)
            do {
                try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
                try data.write(to: directory.appendingPathComponent("contents.xcworkspacedata"))
            } catch {
                return nil
            }
            let digest = data.reduce(UInt64(0xcbf2_9ce4_8422_2325)) { hash, byte in
                (hash ^ UInt64(byte)) &* 0x0000_0100_0000_01B3
            }
            return (directory.path, data.count, digest)
        }
    }
#endif
