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

        @Test(arguments: ["1\u{301}.7", "1.7\u{301}", "\u{663}.1", "1.\u{FF11}"])
        func `only the digits 0 to 9 make a version`(_ text: Swift.String) {
            #expect(Xcode.Workspace.Version(rawValue: text) == nil)
        }

        @Test(arguments: ["0.9", "9.0", "10.25"])
        func `a version keeps its text`(_ text: Swift.String) {
            #expect(Xcode.Workspace.Version(rawValue: text)?.rawValue == text)
        }
    }
#endif
