#if Workspace
    import Xcode

    extension Swift::String {
        init(_ location: Xcode.Workspace.Location) {
            self = location.rawValue
        }
    }
#endif
