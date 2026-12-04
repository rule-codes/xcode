#if Workspace
    import Xcode

    extension Swift::String {
        /// The text of `location`, as a workspace file writes it in a `location` attribute.
        init(_ location: Xcode.Workspace.Location) {
            self = location.rawValue
        }
    }
#endif
