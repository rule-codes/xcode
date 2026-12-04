#if Workspace
    import Xcode

    extension Swift::String {
        /// The text of `token`, as a location writes it before its colon.
        init(_ token: Xcode.Workspace.Location.Scheme.Token) {
            self = token.rawValue
        }
    }
#endif
