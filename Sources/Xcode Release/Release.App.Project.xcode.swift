#if Release
    import Byte
    public import File_System
    public import File_System_Interface
    public import Release_App
    import Xcode_Project

    extension Release.App.Project {
        public static func xcode(_ reading: File.System.Reading) -> Self {
            Self(
                settings: { input in Self.xcode(at: input.project, reading)?.settings(of: input.target) },
                products: { input in Self.xcode(at: input.project, reading)?.products(of: input.target)?.map { .init(_unchecked: $0) } }
            )
        }

        private static func xcode(at path: Path::Path, _ reading: File.System.Reading) -> Xcode.Project? {
            do {
                return try Xcode.Project(parsing: reading.bytes(at: path))
            } catch {
                return nil
            }
        }
    }
#endif
