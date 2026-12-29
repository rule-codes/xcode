#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import File_System
    import Testing
    import Xcode_Workspace

    extension Allocations {
        static let workspace: Xcode.Workspace = Xcode.Workspace(references: [
            .file(.init(scheme: .group, path: "First")),
            .group(.init(name: "Nested", location: .init(scheme: .container, path: ""), references: [])),
        ])
        static let source: Swift.String = {
            do throws(Xcode.Workspace.Error) {
                return try Self.workspace.xml
            } catch {
                preconditionFailure("the workspace of the count could not be written")
            }
        }()
        static let directory: File.Directory = {
            do {
                let directory = try File.Directory(validating: "/tmp/xcode-allocations.xcworkspace")
                try Self.workspace.write(to: directory)
                return directory
            } catch {
                preconditionFailure("the workspace of the count could not be written")
            }
        }()

        @Test
        func `Workspace.parse(_:) allocates in XML.parse`() {
            Self.record("Xcode.Workspace.parse(_:)", expected: 958) {
                do throws(Xcode.Workspace.Error) {
                    Benchmark.consume(try Xcode.Workspace.parse(Self.source))
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }

        @Test
        func `Workspace.xml allocates the XML tree and its text`() {
            Self.record("Xcode.Workspace.xml", expected: 24) {
                do throws(Xcode.Workspace.Error) {
                    Benchmark.consume(try Self.workspace.xml)
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }

        @Test
        func `Workspace.write(to:) allocates the path and the XML`() {
            Self.record("Xcode.Workspace.write(to:)", expected: 40) {
                do throws(Xcode.Workspace.Error) {
                    Benchmark.consume(try Self.workspace.write(to: Self.directory))
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }

        @Test
        func `Workspace.read(from:) allocates the bytes and XML.parse`() {
            Self.record("Xcode.Workspace.read(from:)", expected: 964) {
                do throws(Xcode.Workspace.Error) {
                    Benchmark.consume(try Xcode.Workspace.read(from: Self.directory))
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }
    }
#endif
