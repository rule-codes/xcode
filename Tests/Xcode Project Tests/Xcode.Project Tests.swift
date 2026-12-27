#if Project
    import Testing
    import Xcode_Project

    @Suite
    struct `Xcode.Project Tests` {
        static func project(_ text: Swift.String) throws(Xcode.Project.Error) -> Xcode.Project {
            try Xcode.Project(parsing: text.utf8.map(Byte.init(bitPattern:)))
        }

        @Test
        func `a target takes the project's settings and keeps its own over them, and names the products it links`() throws {
            let project = try Self.project(
                """
                {
                  // A comment, with a "quote"
                  "targets": [
                    {
                      "name": "Example",
                      "build-settings": { "A": "own", "URL": "https://example.com/*not a comment*/,}", },
                      "package-product-members": [ { "product-name": "Sparkle", }, { "path": "x" }, ],
                    },
                  ],
                  /* another comment */
                  "build-settings": { "A": "project", "B": "project", },
                }
                """
            )
            #expect(
                project.settings(of: "Example")
                    == ["A": "own", "B": "project", "URL": "https://example.com/*not a comment*/,}"]
            )
            #expect(project.products(of: "Example") == ["Sparkle"])
            #expect(project.settings(of: "Other") == nil)
        }

        @Test
        func `a document that is no project is refused`() {
            #expect(throws: Xcode.Project.Error.self) { try Self.project("[1]") }
            #expect(throws: Xcode.Project.Error.self) { try Self.project("{") }
        }
    }
#endif
