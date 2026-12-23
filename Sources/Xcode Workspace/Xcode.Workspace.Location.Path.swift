#if Workspace
    public import Xcode

    extension Xcode.Workspace.Location {
        public struct Path: Sendable, Equatable, ExpressibleByStringLiteral {
            public let rawValue: Swift::String

            public init(rawValue: Swift::String) {
                self.rawValue = rawValue
            }

            public init(stringLiteral value: Swift::String) {
                self.rawValue = value
            }
        }
    }

    extension Xcode.Workspace.Location.Path: Swift.Hashable {}
#endif
