#if Workspace
    import Xcode

    extension Swift::String {
        /// The text of `scheme`, as a location writes it before its colon.
        init(_ scheme: Xcode.Workspace.Location.Scheme) {
            self = scheme.rawValue
        }
    }
#endif
