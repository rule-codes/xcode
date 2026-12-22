#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import File_System
    import File_System_Interface
    import Plist
    import Process
    import Process_Interface
    import Testing
    import Xcode_Archive

    extension Allocations {
        // SAFETY: made once and never mutated; the suite runs serialized.
        nonisolated(unsafe) static let options = Xcode.Archive.Options(method: .developerID)

        @Test
        func `Options.plist() allocates the property list, its XML tree and its bytes`() {
            Self.record("Xcode.Archive.Options.plist()", expected: 15) {
                do throws(Plist.Error) {
                    Benchmark.consume(try Self.options.plist())
                } catch {
                    preconditionFailure("the counted call took its error path")
                }
            }
        }

        @Test
        func `Archive.process(_:writing:) allocates the contexts of its two operations`() {
            Self.record("Xcode.Archive.process(_:writing:)", expected: 2) {
                Benchmark.consume(Xcode.Archive.process(.spawn, writing: .system))
            }
        }
    }
#endif
