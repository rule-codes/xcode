#if Workspace
    import Testing
    import Xcode_Workspace

    @Suite
    struct `Xcode.Workspace.Version Tests` {
        @Test
        func `a version is two numbers around one full stop`() {
            #expect(Xcode.Workspace.Version(rawValue: "1.0") == .v1_0)
            for text in ["1", "1.0.1", "1.", ".0", "1.x", "x.1", ""] {
                #expect(Xcode.Workspace.Version(rawValue: text) == nil)
            }
        }
    }
#endif
