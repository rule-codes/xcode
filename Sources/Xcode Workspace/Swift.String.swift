#if Workspace
    import Xcode

    extension Swift::String {
        init(_ value: Xcode.Workspace.Location.Path) {
            self = value.rawValue
        }

        init(_ value: Xcode.Workspace.Version) {
            self = value.rawValue
        }
    }
#endif
