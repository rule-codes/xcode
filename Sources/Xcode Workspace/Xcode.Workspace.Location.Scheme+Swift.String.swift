#if Workspace
    import Xcode

    extension Swift::String {
        init(_ scheme: Xcode.Workspace.Location.Scheme) {
            self = scheme.rawValue
        }
    }
#endif
