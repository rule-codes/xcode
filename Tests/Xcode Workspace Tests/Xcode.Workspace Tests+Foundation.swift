#if Workspace
    import Foundation
    import IETF_RFC_9923

    enum Fixture {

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
            let digest = IETF.RFC.`9923`.`FNV-1a`<UInt64>.hash(data)
            return (directory.path, data.count, digest)
        }
    }
#endif
