#if Scheme
    public import Xcode

    extension Xcode.Scheme {
        public struct Build: Sendable, Equatable {
            public var reference: Reference

            public init(reference: Reference) {
                self.reference = reference
            }
        }
    }

    extension Xcode.Scheme.Build: Swift.Hashable {}
#endif
