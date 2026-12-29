#if Scheme
    public import Xcode

    extension Xcode.Scheme {
        public enum Error: Swift.Error, Sendable, Equatable {
            case path
            case create
            case write
            case unrepresentableInXML
        }
    }
#endif
