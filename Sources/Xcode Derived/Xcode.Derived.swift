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
            let text = path.portable
            var rest = text[...]
            var previous: Substring = ""
            while !rest.isEmpty {
                let component = rest.prefix { $0 != "/" }
                rest = rest.dropFirst(component.count)
                if previous == "DerivedData", component.contains("-") {
                    do throws(File.Path.Error) {
                        self.init(folder: File.Directory(try File.Path(validating: Swift.String(text.dropLast(rest.count)))))
                        return
                    } catch {
                        return nil
                    }
                }
                previous = component
                rest = rest.dropFirst()
            }
            return nil
        }
    }

    extension Xcode.Derived {
        private static let record: File.Path = "info.plist"

        public func workspace() throws(Self.Error) -> File.Path {
            let bytes: [UInt8]
            do throws(File.System.Read.Full.Error) {
                bytes = try File(folder.path / Self.record).read.bytes().map(\.bitPattern)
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
