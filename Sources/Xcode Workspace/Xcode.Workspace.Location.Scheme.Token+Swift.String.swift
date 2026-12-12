#if Workspace
    import Xcode

    extension Swift::String {
        init(_ token: Xcode.Workspace.Location.Scheme.Token) {
            self = token.rawValue
        }
    }
#endif
