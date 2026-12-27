#if Project
    extension Xcode {
        public struct Project: Sendable, Equatable {
            public let settings: [Swift.String: Swift.String]

            public let targets: [Target]

            public init(settings: [Swift.String: Swift.String], targets: [Target]) {
                self.settings = settings
                self.targets = targets
            }
        }
    }

    extension Xcode.Project {
        public func settings(of name: Swift.String) -> [Swift.String: Swift.String]? {
            targets.first { $0.name == name }.map { target in settings.merging(target.settings) { _, own in own } }
        }

        public func products(of name: Swift.String) -> [Swift.String]? {
            targets.first { $0.name == name }?.products
        }
    }

    extension Xcode.Project: Swift.Hashable {}
#endif
