#if Derived
    public import File_System
    import Plist
    public import Xcode

    extension Xcode {

        public struct Derived: Sendable, Hashable {
            public let folder: File.Directory

            public init(folder: File.Directory) {
                self.folder = folder
            }
        }
    }

    extension Xcode.Derived {

        public init?(containing path: File.Path) {
            let text = path.string
            var start = text.startIndex
            var previous = text[start..<start]
            while start < text.endIndex {
                let end = text[start...].firstIndex(of: "/") ?? text.endIndex
                let component = text[start..<end]
                if previous == "DerivedData", component.contains("-") {
                    do throws(File.Path.Error) {
                        self.init(folder: File.Directory(try File.Path(validating: Swift.String(text[..<end]))))
                        return
                    } catch {
                        return nil
                    }
                }
                previous = component
                start = end == text.endIndex ? end : text.index(after: end)
            }
            return nil
        }
    }

    extension Xcode.Derived {

        public func workspace() throws(Self.Error) -> File.Path {
            let record = folder[file: File.Path.Component(unchecked: "info.plist")]
            let bytes: [UInt8]
            do throws(File.System.Read.Full.Error) {
                bytes = try File(record.path).read.bytes().map(\.bitPattern)
            } catch {
                throw .unreadable(error)
            }
            let plist: Plist
            do throws(Plist.Error) {
                plist = try Plist.parse(bytes)
            } catch {
                throw .malformed(error)
            }
            guard case .string(let text) = plist["WorkspacePath"].value else { throw .unnamed }
            do throws(File.Path.Error) {
                return try File.Path(validating: text)
            } catch {
                throw .unnamed
            }
        }
    }
#endif
