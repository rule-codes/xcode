#if Archive
    public import Xcode_Archive

    extension Xcode.Archive {
        public enum Laws {}
    }

    extension Xcode.Archive.Laws {
        public static func exports(
            _ request: Xcode.Archive.Request,
            to folder: Path::Path,
            with archive: some Xcode.Archive.Interface,
            as options: Xcode.Archive.Options
        ) throws(Xcode.Archive.Failure) -> Swift.Bool {
            try archive.build(request)
            do throws(Xcode.Archive.Failure) {
                try archive.export(request.archive, to: folder, as: options)
            } catch {
                return false
            }
            return true
        }
    }
#endif
