#if Archive
    public import Byte
    public import Plist

    extension Xcode.Archive {
        public struct Options: Sendable, Equatable {
            public let method: Xcode.Archive.Method

            public let team: Swift.String?

            public init(method: Xcode.Archive.Method, team: Swift.String? = nil) {
                self.method = method
                self.team = team
            }
        }
    }

    extension Xcode.Archive.Options {
        public var members: [(key: Swift.String, value: Plist.Value)] {
            var members: [(key: Swift.String, value: Plist.Value)] = [("method", .string(method.rawValue))]
            if let team { members.append(("teamID", .string(team))) }
            if method == .appStoreConnect {
                members += [
                    ("destination", .string("export")),
                    ("signingStyle", .string("automatic")),
                    ("uploadSymbols", .bool(true)),
                    ("manageAppVersionAndBuildNumber", .bool(false)),
                ]
            }
            return members
        }

        public func plist() throws(Plist.Error) -> [Byte] {
            try Plist(.dictionary(members)).serialize(format: .xml).map(Byte.init(bitPattern:))
        }
    }

    extension Xcode.Archive.Options: Swift.Hashable {}
#endif
