#if Scheme
    import Testing
    import Xcode_Scheme

    @Suite
    struct `Xcode.Scheme.Version Tests` {
        @Test
        func `a version is two numbers around one full stop`() {
            #expect(Xcode.Scheme.Version(rawValue: "1.7") == .v1_7)
            for text in ["1", "1.7.1", "1.", ".7", "1.x", ""] {
                #expect(Xcode.Scheme.Version(rawValue: text) == nil)
            }
        }
    }
#endif
