#if Release
    import File_System
    import File_System_Interface
    import Release_App
    import Testing
    import Xcode_Release

    @Suite
    struct `Release.App.Project.xcode Tests` {
        static func reading(_ text: Swift.String) -> File.System.Reading {
            File.System.Reading(
                exists: { _ in true },
                info: { input throws(Kernel.File.Stats.Error) in try File.System.Reading.system.info(at: input.path, links: input.links) },
                bytes: { _ throws(File.System.Read.Full.Error) in text.utf8.map(Byte.init(bitPattern:)) },
                list: { input throws(File.Directory.Contents.Error) in try File.System.Reading.system.list(at: input.directory) }
            )
        }

        static let document = """
            {
              "targets": [
                { "name": "Example", "build-settings": { "A": "own" }, "package-product-members": [ { "product-name": "Sparkle" } ] },
              ],
              "build-settings": { "B": "project" },
            }
            """

        @Test
        func `the project file answers a target's settings and linked products`() {
            let project = Release.App.Project.xcode(Self.reading(Self.document))
            #expect(project.settings(of: "Example", in: "/w/App.xcodeproj/project.xcproj") == ["A": "own", "B": "project"])
            #expect(project.products(of: "Example", in: "/w/App.xcodeproj/project.xcproj")?.map { "\($0)" } == ["Sparkle"])
        }

        @Test
        func `a file that is no project answers nothing`() {
            let project = Release.App.Project.xcode(Self.reading("[1]"))
            #expect(project.settings(of: "Example", in: "/w/App.xcodeproj/project.xcproj") == nil)
            #expect(project.products(of: "Example", in: "/w/App.xcodeproj/project.xcproj") == nil)
        }
    }
#endif
