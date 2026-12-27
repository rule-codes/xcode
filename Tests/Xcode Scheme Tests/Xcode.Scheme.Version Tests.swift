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

        @Test(arguments: ["1\u{301}.7", "1.7\u{301}", "\u{663}.1", "1.\u{FF11}"])
        func `only the digits 0 to 9 make a version`(_ text: Swift.String) {
            #expect(Xcode.Scheme.Version(rawValue: text) == nil)
        }

        @Test(arguments: ["0.9", "9.0", "10.25"])
        func `a version keeps its text`(_ text: Swift.String) {
            #expect(Xcode.Scheme.Version(rawValue: text)?.rawValue == text)
        }
    }
#endif
