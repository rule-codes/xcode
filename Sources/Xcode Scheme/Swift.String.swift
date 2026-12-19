#if Scheme
    import Xcode

    extension Swift::String {
        init(_ value: Xcode.Scheme.Version) {
            self = value.rawValue
        }
    }
#endif
