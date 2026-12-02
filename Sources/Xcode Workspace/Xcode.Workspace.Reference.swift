#if Workspace
    public import Xcode

    extension Xcode.Workspace {
        public indirect enum Reference: Sendable, Equatable {
            case file(Location)
            case group(Group)
        }
    }
#endif
