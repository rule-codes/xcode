#if Project
    extension Xcode.Project {
        public struct Target: Sendable, Equatable {
            public let name: Swift.String

            public let settings: [Swift.String: Swift.String]

            public let products: [Swift.String]

            public init(name: Swift.String, settings: [Swift.String: Swift.String], products: [Swift.String]) {
                self.name = name
                self.settings = settings
                self.products = products
            }
        }
    }

    extension Xcode.Project.Target: Swift.Hashable {}
#endif
