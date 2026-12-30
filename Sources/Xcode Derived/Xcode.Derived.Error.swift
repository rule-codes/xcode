#if Derived
    public import File_System
    public import Plist

    extension Xcode.Derived {

        public enum Error: Swift.Error, Sendable {
            case unreadable(File.System.Read.Full.Error)

            case malformed(Plist.Error)

            case unnamed
        }
    }

    extension Xcode.Derived.Error: Swift.Equatable {}
#endif
