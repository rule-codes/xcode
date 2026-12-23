#if Workspace
    public import Xcode

    extension Xcode.Workspace {
        public struct Location: Sendable, Equatable {
            public let scheme: Scheme
            public let path: Path

            public init(scheme: Scheme, path: Path) {
                self.scheme = scheme
                self.path = path
            }
        }
    }

    extension Xcode.Workspace.Location {
        public var rawValue: Swift::String {
            "\(Swift::String(scheme)):\(Swift::String(path))"
        }

        public init?(rawValue: Swift::String) {
            guard let separator = rawValue.firstIndex(of: ":") else { return nil }
            let rawScheme = Swift::String(rawValue[..<separator])
            guard let scheme = Scheme(rawValue: rawScheme) else { return nil }

            self.init(
                scheme: scheme,
                path: Path(rawValue: Swift::String(rawValue[rawValue.index(after: separator)...]))
            )
        }
    }

    extension Xcode.Workspace.Location: Swift.Hashable {}
#endif
