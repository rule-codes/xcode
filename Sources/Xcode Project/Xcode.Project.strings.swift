#if Project
    public import Byte
    import IETF_RFC_8259

    extension Xcode.Project {
        public init(parsing bytes: [Byte]) throws(Xcode.Project.Error) {
            let document: IETF.RFC.`8259`.Value
            do throws(IETF.RFC.`8259`.Error) {
                document = try IETF.RFC.`8259`.Decode.parse(Self.strict(bytes))
            } catch {
                throw .unreadable("\(error)")
            }
            guard document.object != nil else { throw .unreadable("the document is not an object") }
            var targets: [Target] = []
            for target in document["targets"]?.array ?? [] {
                guard let name = target["name"]?.string else { throw .unreadable("a target has no name") }
                var products: [Swift.String] = []
                for member in target["package-product-members"]?.array ?? [] {
                    if let product = member["product-name"]?.string { products.append(product) }
                }
                targets.append(.init(name: name, settings: Self.strings(target["build-settings"]), products: products))
            }
            self.init(settings: Self.strings(document["build-settings"]), targets: targets)
        }

        private static func strings(_ value: IETF.RFC.`8259`.Value?) -> [Swift.String: Swift.String] {
            var strings: [Swift.String: Swift.String] = [:]
            guard let object = value?.object else { return strings }
            for member in object {
                if let text = member.value.string { strings[member.key] = text }
            }
            return strings
        }

        static func strict(_ bytes: [Byte]) -> [Byte] {
            var result: [Byte] = []
            result.reserveCapacity(bytes.count)
            let quote = Byte(bitPattern: UInt8(ascii: "\""))
            let backslash = Byte(bitPattern: UInt8(ascii: "\\"))
            let slash = Byte(bitPattern: UInt8(ascii: "/"))
            let star = Byte(bitPattern: UInt8(ascii: "*"))
            let comma = Byte(bitPattern: UInt8(ascii: ","))
            let newline = Byte(bitPattern: UInt8(ascii: "\n"))
            var index = bytes.startIndex
            var quoted = false
            var pending: Int?
            while index < bytes.endIndex {
                let byte = bytes[index]
                let next = index + 1 < bytes.endIndex ? bytes[index + 1] : nil
                if quoted {
                    result.append(byte)
                    if byte == backslash, let next {
                        result.append(next)
                        index += 2
                        continue
                    }
                    quoted = byte != quote
                } else if byte == slash, next == slash {
                    while index < bytes.endIndex, bytes[index] != newline { index += 1 }
                    continue
                } else if byte == slash, next == star {
                    index += 2
                    while index + 1 < bytes.endIndex, !(bytes[index] == star && bytes[index + 1] == slash) { index += 1 }
                    index = Swift.min(index + 2, bytes.endIndex)
                    continue
                } else {
                    if byte == Byte(bitPattern: UInt8(ascii: "}")) || byte == Byte(bitPattern: UInt8(ascii: "]")), let trailing = pending {
                        result.remove(at: trailing)
                    }
                    if byte == comma {
                        pending = result.count
                    } else if ![Byte(bitPattern: UInt8(ascii: " ")), Byte(bitPattern: UInt8(ascii: "\t")), newline, Byte(bitPattern: UInt8(ascii: "\r"))].contains(byte) {
                        pending = nil
                    }
                    quoted = byte == quote
                    result.append(byte)
                }
                index += 1
            }
            return result
        }
    }
#endif
