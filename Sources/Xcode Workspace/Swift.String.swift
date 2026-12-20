#if Workspace
    import Xcode

    extension Swift::String {
        init(_ value: Xcode.Workspace.Location.Path) {
            self = value.rawValue
        }

        init(_ value: Xcode.Workspace.Version) {
            self = value.rawValue
        }

        init(_ location: Xcode.Workspace.Location) {
            self = location.rawValue
        }

        init(_ scheme: Xcode.Workspace.Location.Scheme) {
            self = scheme.rawValue
        }

        init(_ token: Xcode.Workspace.Location.Scheme.Token) {
            self = token.rawValue
        }
    }
#endif
