#if Archive
    extension Xcode.Archive {
        public struct Failure: Swift.Error, Sendable, Equatable, CustomStringConvertible {
            public let description: Swift.String

            public init(_ description: Swift.String) {
                self.description = description
            }
        }
    }
#endif

extension Xcode.Archive.Failure: Swift.Hashable {}
