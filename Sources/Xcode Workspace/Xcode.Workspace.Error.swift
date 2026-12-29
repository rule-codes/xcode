#if Workspace
    public import Xcode

    extension Xcode.Workspace {
        public enum Error: Swift.Error, Sendable, Equatable {
            case path
            case create
            case write
            case read
            case invalidBundle
            case malformedXML
            case invalidRoot(Swift.String)
            case invalidAttributes(element: Swift.String)
            case invalidAttribute(element: Swift.String, name: Swift.String)
            case unhandledNode(Swift.String)
            case unrepresentableInXML
        }
    }

    extension Xcode.Workspace.Error: Swift.Hashable {}
#endif
