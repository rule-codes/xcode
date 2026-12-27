#if Archive
    public import File_System
    public import File_System_Interface
    public import Interface
    import Plist
    import Byte
    public import Path
    public import Process
    public import Process_Interface

    extension Xcode {
        @Interface(inputConformances: ["Swift.Sendable"])
        public struct Archive: Archive.Interface, Sendable {
            public protocol Interface {
                func build(_ request: Xcode.Archive.Request) throws(Xcode.Archive.Failure)

                func export(_ archive: Path::Path, to folder: Path::Path, as options: Xcode.Archive.Options) throws(Xcode.Archive.Failure)
            }
        }
    }

    extension Xcode.Archive {
        public static func process(
            _ running: Process.Running,
            writing: File.System.Writing,
            authentication: Xcode.Archive.Authentication? = nil
        ) -> Self {
            let signed = authentication?.arguments ?? []
            return Self(
                build: { input throws(Xcode.Archive.Failure) in
                    try Xcode.Archive.run(running, input.request.arguments + signed, "xcodebuild could not archive \(input.request.scheme)")
                },
                export: { input throws(Xcode.Archive.Failure) in
                    let file = input.folder / ("ExportOptions.plist" as Path::Path)
                    let options: [Byte]
                    do throws(Plist.Error) {
                        options = try input.options.plist()
                    } catch {
                        throw .init("the export options are no property list: \(error)")
                    }
                    do throws(File.System.Write.Atomic.Error) {
                        try writing.write(options, to: file, intermediates: .created, options: .init())
                    } catch {
                        throw .init("the export options could not be written to \(file.string): \(error)")
                    }
                    try Xcode.Archive.run(
                        running,
                        [
                            "-exportArchive", "-archivePath", input.archive.string, "-exportOptionsPlist", file.string,
                            "-exportPath", input.folder.string, "-allowProvisioningUpdates", "-quiet",
                        ] + signed,
                        "xcodebuild could not export \(input.archive.string)"
                    )
                }
            )
        }

        static func run(_ running: Process.Running, _ arguments: [Swift.String], _ refusal: Swift.String) throws(Xcode.Archive.Failure) {
            let configuration = Process.Spawn.Configuration(executable: "xcodebuild", arguments: arguments, stdout: .pipe, stderr: .pipe)
            let ran: Process.Output
            do throws(Process.Error) {
                ran = try running(configuration)
            } catch {
                throw .init("xcodebuild could not start: \(error)")
            }
            guard ran.status != .exited(code: 0) else { return }
            let said = Swift.String(decoding: (ran.stderr ?? []) + (ran.stdout ?? []), as: Swift.UTF8.self)
                .split(separator: "\n").suffix(20).joined(separator: "\n")
            throw .init(said.isEmpty ? refusal : "\(refusal):\n\(said)")
        }
    }
#endif
