#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Xcode_Scheme

    extension Allocations {
        static let scheme: Xcode.Scheme = {
            let reference = Xcode.Scheme.Reference(
                blueprint: "Workspace-Package",
                name: "Workspace-Package",
                container: "container:Application"
            )
            return Xcode.Scheme(build: [.init(reference: reference)], test: [.init(reference: reference)])
        }()

        @Test
        func `Scheme.xml allocates the XML tree and its text`() {
            Self.record("Xcode.Scheme.xml", expected: 84) {
                do throws(Xcode.Scheme.Error) {
                    Benchmark.consume(try Self.scheme.xml)
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }

        @Test
        func `Scheme.write(_:to:) allocates the paths and the XML`() {
            Self.record("Xcode.Scheme.write(_:to:)", expected: 104) {
                do throws(Xcode.Scheme.Error) {
                    try Self.scheme.write("Allocations", to: "/tmp/xcode-allocations.xcworkspace")
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }
    }
#endif
