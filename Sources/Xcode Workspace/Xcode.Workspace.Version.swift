#if Workspace
    public import Xcode

    extension Xcode.Workspace {
        public struct Version: Sendable, Equatable {
            public let rawValue: Swift::String

            private init(known rawValue: Swift::String) {
                self.rawValue = rawValue
            }

            public init?(rawValue: Swift::String) {
                let parts = rawValue.split(separator: ".", omittingEmptySubsequences: false)
                guard parts.count == 2,
                    parts.allSatisfy({ !$0.isEmpty && $0.allSatisfy { "0"..."9" ~= $0 } })
                else { return nil }
                self.rawValue = rawValue
            }
        }
    }

    extension Xcode.Workspace.Version {

        public static let v1_0 = Self(known: "1.0")
    }
#endif
