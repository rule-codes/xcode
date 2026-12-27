#if Project
    extension Xcode.Project {
        public enum Error: Swift.Error, Sendable, Equatable {
            case unreadable(Swift.String)
        }
    }

    extension Xcode.Project.Error: Swift.Hashable {}
#endif
