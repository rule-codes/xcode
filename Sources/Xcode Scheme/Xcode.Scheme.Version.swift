#if Scheme
    public import Xcode

    extension Xcode.Scheme {
        public struct Version: Sendable, Equatable {
            public let rawValue: Swift::String

            private init(known rawValue: Swift::String) {
                self.rawValue = rawValue
            }

            public init?(rawValue: Swift::String) {
                guard let dot = rawValue.firstIndex(of: ".") else { return nil }
                let major = rawValue[..<dot]
                let minor = rawValue[rawValue.index(after: dot)...]
                guard !major.isEmpty, major.utf8.allSatisfy({ 0x30...0x39 ~= $0 }),
                    !minor.isEmpty, minor.utf8.allSatisfy({ 0x30...0x39 ~= $0 })
                else { return nil }
                self.rawValue = rawValue
            }
        }
    }

    extension Xcode.Scheme.Version {

        public static let v1_7 = Self(known: "1.7")
    }

    extension Xcode.Scheme.Version: Swift.Hashable {}
#endif
