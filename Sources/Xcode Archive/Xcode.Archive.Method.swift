#if Archive
    extension Xcode.Archive {
        public enum Method: Swift.String, Sendable, Equatable, CaseIterable {
            case developerID = "developer-id"

            case appStoreConnect = "app-store-connect"
        }
    }
#endif
