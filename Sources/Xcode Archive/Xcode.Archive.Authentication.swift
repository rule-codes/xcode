#if Archive
    public import Path

    extension Xcode.Archive {
        public struct Authentication: Sendable, Equatable {
            public let key: Path::Path

            public let id: Swift.String

            public let issuer: Swift.String

            public init(key: Path::Path, id: Swift.String, issuer: Swift.String) {
                self.key = key
                self.id = id
                self.issuer = issuer
            }
        }
    }

    extension Xcode.Archive.Authentication {
        public var arguments: [Swift.String] {
            ["-allowProvisioningUpdates", "-authenticationKeyPath", key.string, "-authenticationKeyID", id, "-authenticationKeyIssuerID", issuer]
        }
    }

    extension Xcode.Archive.Authentication: Swift.Hashable {}
#endif
