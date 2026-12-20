/// The C layout of the first type described by an Objective-C encoding.
public struct ObjectiveCTypeLayout: Equatable, Sendable {
    public let size: Int
    public let alignment: Int
    public let consumedBytes: Int

    public init?(encoding: String) {
        var parser = Parser(bytes: Array(encoding.utf8))
        guard let layout = parser.type() else { return nil }
        size = layout.size
        alignment = layout.alignment
        consumedBytes = parser.index
    }

    public static func size(of encoding: String) -> Int? {
        guard let layout = Self(encoding: encoding), layout.consumedBytes == encoding.utf8.count else { return nil }
        return layout.size
    }

    private struct Parser {
        let bytes: [UInt8]
        var index = 0
        static let word = MemoryLayout<UnsafeRawPointer>.size
        private var current: UInt8? { index < bytes.count ? bytes[index] : nil }

        mutating func number() -> Int? {
            var value = 0
            var found = false
            while let byte = current, (48...57).contains(byte) {
                let (product, overflow) = value.multipliedReportingOverflow(by: 10)
                let (sum, additionOverflow) = product.addingReportingOverflow(Int(byte - 48))
                guard !overflow, !additionOverflow else { return nil }
                value = sum
                index += 1
                found = true
            }
            return found ? value : nil
        }

        private func aligned(_ value: Int, to alignment: Int) -> Int? {
            let remainder = value % alignment
            if remainder == 0 { return value }
            let (result, overflow) = value.addingReportingOverflow(alignment - remainder)
            return overflow ? nil : result
        }

        mutating func quotedName() -> Bool {
            guard current == 34 else { return true }
            index += 1
            while let byte = current, byte != 34 {
                index += 1
                if byte == 92, current != nil { index += 1 }
            }
            guard current == 34 else { return false }
            index += 1
            return true
        }

        mutating func type(depth: Int = 0) -> (size: Int, alignment: Int)? {
            guard depth < 128 else { return nil }
            while let byte = current, "rnNoORVAj".utf8.contains(byte) { index += 1 }
            guard let byte = current else { return nil }
            index += 1
            switch Character(UnicodeScalar(byte)) {
            case "c", "C", "B": return (1, 1)
            case "s", "S": return (2, 2)
            case "i", "I", "l", "L", "f": return (4, 4)
            case "q", "Q", "d": return (8, 8)
            case "D":
                #if arch(x86_64)
                return (16, 16)
                #else
                return (8, 8)
                #endif
            case "*", "#", ":": return (Self.word, Self.word)
            case "v", "?": return (0, 1)
            case "@":
                if current == 63 {
                    index += 1
                    if current == 60 {
                        index += 1
                        while let next = current, next != 62 {
                            guard type(depth: depth + 1) != nil else { return nil }
                        }
                        guard current == 62 else { return nil }
                        index += 1
                    }
                } else if !quotedName() { return nil }
                return (Self.word, Self.word)
            case "^":
                guard type(depth: depth + 1) != nil else { return nil }
                return (Self.word, Self.word)
            case "[":
                guard let count = number(), let member = type(depth: depth + 1), current == 93 else { return nil }
                index += 1
                let (extent, overflow) = count.multipliedReportingOverflow(by: member.size)
                return overflow ? nil : (extent, member.alignment)
            case "{", "(":
                let isUnion = byte == 40
                let close: UInt8 = isUnion ? 41 : 125
                while let next = current, next != 61, next != close { index += 1 }
                var size = 0
                var alignment = 1
                if current == 61 {
                    index += 1
                    while let next = current, next != close {
                        guard quotedName(), let member = type(depth: depth + 1) else { return nil }
                        alignment = max(alignment, member.alignment)
                        if isUnion {
                            size = max(size, member.size)
                        } else {
                            guard let start = aligned(size, to: member.alignment) else { return nil }
                            let (end, overflow) = start.addingReportingOverflow(member.size)
                            guard !overflow else { return nil }
                            size = end
                        }
                    }
                }
                guard current == close, let extent = aligned(size, to: alignment) else { return nil }
                index += 1
                return (extent, alignment)
            case "b":
                guard let bits = number(), let rounded = aligned(bits, to: 8) else { return nil }
                return (rounded / 8, 1)
            default: return nil
            }
        }
    }
}
