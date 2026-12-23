/// A type of an argument or a result that can go between Objective-C and JavaScript.
@frozen public enum NativeType: Equatable, Sendable {
    case void
    case boolean
    /// Integers of up to 32 bits, by their size in bytes.
    case integer(size: Int, isSigned: Bool)
    case long(isSigned: Bool)
    case float
    case double
    /// An object, of a class if the encoding names one.
    case object(class: String?)
    case point, size, rect, range

    /// Reads a type's encoding. It is nil for a type that JavaScript has nothing for.
    public init?(encoding: String) {
        let text = encoding.drop { "rnNoORVA".contains($0) }
        switch text.first {
        case "v": self = .void
        case "B": self = .boolean
        case "c": self = .integer(size: 1, isSigned: true)
        case "C": self = .integer(size: 1, isSigned: false)
        case "s": self = .integer(size: 2, isSigned: true)
        case "S": self = .integer(size: 2, isSigned: false)
        case "i": self = .integer(size: 4, isSigned: true)
        case "I": self = .integer(size: 4, isSigned: false)
        case "q", "l": self = .long(isSigned: true)
        case "Q", "L": self = .long(isSigned: false)
        case "f": self = .float
        case "d": self = .double
        case "@":
            let rest = text.dropFirst()
            // A block, which is not made from a function.
            if rest.first == "?" { return nil }
            guard rest.first == "\"" else {
                self = .object(class: nil)
                return
            }
            // The class, and then any protocols: @"NSString", @"<NSCopying>" or @"NSView<NSCopying>".
            let name = rest.dropFirst().prefix { $0 != "\"" && $0 != "<" }
            self = .object(class: name.isEmpty ? nil : String(name))
        case "{":
            switch text.dropFirst().prefix(while: { $0 != "=" && $0 != "}" }) {
            case "CGPoint", "_NSPoint": self = .point
            case "CGSize", "_NSSize": self = .size
            case "CGRect", "_NSRect": self = .rect
            case "_NSRange": self = .range
            default: return nil
            }
        default: return nil
        }
    }

    /// The types in a method's encoding, "v24@0:8i16", without the offsets: "v", "@", ":" and "i".
    public static func encodings(ofMethod encoding: String) -> [String] {
        let text = Array(encoding)
        var result: [String] = [], index = 0
        while index < text.count {
            let start = index
            var depth = 0, isEnded = false
            while index < text.count, !isEnded {
                switch text[index] {
                case "{", "(", "[": depth += 1
                case "}", ")", "]":
                    depth -= 1
                    isEnded = depth == 0
                case "\"":
                    index += 1
                    while index < text.count, text[index] != "\"" { index += 1 }
                    isEnded = depth == 0
                case "@":
                    // A class's name, or a mark for a block, belongs to the type.
                    let next = index + 1 < text.count ? text[index + 1] : " "
                    if next == "?" { index += 1 }
                    isEnded = depth == 0 && next != "\""
                case "^", "r", "n", "N", "o", "O", "R", "V", "A": break
                default: isEnded = depth == 0
                }
                index += 1
            }
            result.append(String(text[start..<index]))
            while index < text.count, text[index].isNumber || text[index] == "-" || text[index] == "+" { index += 1 }
        }
        return result
    }
}
