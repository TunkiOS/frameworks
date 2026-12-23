#if canImport(FoundationEssentials)
import FoundationEssentials
#else
import Foundation
#endif

/// The classes of items as the interface of files of keychains has them: numbers.
public enum LegacyItemClass {
    public static let internetPassword: UInt32 = 0x696e_6574, genericPassword: UInt32 = 0x6765_6e70, certificate: UInt32 = 0x8000_1000
    public static let publicKey: UInt32 = 0x0f, privateKey: UInt32 = 0x10, symmetricKey: UInt32 = 0x11

    /// The class of an item with a number, and the class of a key.
    public static func names(_ code: UInt32) -> (itemClass: String, keyClass: String?)? {
        switch code {
        case internetPassword: (ItemKey.internetPassword, nil)
        case genericPassword: (ItemKey.genericPassword, nil)
        case certificate: (ItemKey.certificate, nil)
        case publicKey: (ItemKey.key, "0")
        case privateKey: (ItemKey.key, "1")
        case symmetricKey: (ItemKey.key, "2")
        default: nil
        }
    }

    public static func code(_ item: KeychainItem) -> UInt32 {
        switch item.itemClass {
        case ItemKey.internetPassword: return internetPassword
        case ItemKey.genericPassword: return genericPassword
        case ItemKey.certificate: return certificate
        default:
            if let given = item.attributes[ItemKey.keyClass] {
                if given.matches(.string("1")) || given == .number(1) { return privateKey }
                if given.matches(.string("2")) || given == .number(2) { return symmetricKey }
            }
            return publicKey
        }
    }
}

/// Four characters as a number, the first highest.
public enum FourCharacters {
    public static func text(_ code: UInt32) -> String {
        String(String.UnicodeScalarView([24, 16, 8, 0].map { Unicode.Scalar(UInt8(truncatingIfNeeded: code >> $0)) }))
    }

    /// Text that is shorter has zeros at its end.
    public static func code(_ text: String) -> UInt32 {
        let bytes = text.unicodeScalars.prefix(4).map { $0.value & 0xff }
        return (0..<4).reduce(0) { $0 << 8 | ($1 < bytes.count ? bytes[$1] : 0) }
    }
}

/// The attributes of items as bytes. They are named by numbers whose four characters are the names of the other interface.
public enum LegacyAttribute {
    private enum Layout { case text, bytes, code, number, flag, date, authentication }

    private static func layout(_ name: String) -> Layout {
        switch name {
        case "gena", "ssig", "klbl", "atag": .bytes
        case "crtr", "type", "ptcl": .code
        case "port", "ctyp", "cenc", "crtp", "crnc", "scrp": .number
        case "invi", "nega", "cusi": .flag
        case "cdat", "mdat": .date
        case "atyp": .authentication
        default: .text
        }
    }

    private static func word(_ value: UInt32) -> Data { withUnsafeBytes(of: value) { Data($0) } }

    /// A number of any of the sizes in the order of the machine.
    private static func number(_ bytes: Data) -> Int64? {
        guard [1, 2, 4, 8].contains(bytes.count) else { return nil }
        return Int64(bitPattern: bytes.reversed().reduce(UInt64(0)) { $0 << 8 | UInt64($1) })
    }

    /// Text without the zeros that end it in C.
    private static func trimmed(_ bytes: Data) -> Data { Data(bytes.prefix((bytes.lastIndex { $0 != 0 }.map { bytes.distance(from: bytes.startIndex, to: $0) + 1 }) ?? 0)) }

    /// A time as year, month, day, hour, minute, second and "Z".
    static func zulu(_ time: Double) -> String {
        let seconds = Int(time.rounded(.down)), day = Int((Double(seconds) / 86400).rounded(.down)), rest = seconds - day * 86400
        // Days since the first of March of the year 0, in cycles of 400 years.
        let days = day + 730_791, cycle = Int((Double(days) / 146_097).rounded(.down)), inCycle = days - cycle * 146_097
        let yearInCycle = (inCycle - inCycle / 1460 + inCycle / 36524 - inCycle / 146_096) / 365
        let dayOfYear = inCycle - (365 * yearInCycle + yearInCycle / 4 - yearInCycle / 100), month = (5 * dayOfYear + 2) / 153
        let number = month < 10 ? month + 3 : month - 9, year = yearInCycle + cycle * 400 + (number <= 2 ? 1 : 0)
        func digits(_ value: Int, _ count: Int) -> String {
            let text = String(value)
            return String(repeating: "0", count: max(0, count - text.count)) + text
        }
        return digits(year, 4) + digits(number, 2) + digits(dayOfYear - (153 * month + 2) / 5 + 1, 2)
            + digits(rest / 3600, 2) + digits(rest / 60 % 60, 2) + digits(rest % 60, 2) + "Z"
    }

    /// The bytes of an item's attribute, or nil if it hasn't that.
    public static func bytes(_ item: KeychainItem, _ tag: UInt32) -> Data? {
        let name = FourCharacters.text(tag)
        guard let value = item.attributes[name] else { return nil }
        switch (layout(name), value) {
        case (.text, .string(let text)), (.bytes, .string(let text)): return Data(text.utf8)
        case (.text, .data(let data)), (.bytes, .data(let data)): return data
        case (.text, .number(let number)): return Data(String(number).utf8)
        case (.code, .string(let text)): return word(FourCharacters.code(text))
        case (.code, .number(let number)), (.number, .number(let number)): return word(UInt32(truncatingIfNeeded: number))
        case (.number, .flag(let flag)): return word(flag ? 1 : 0)
        case (.number, .string(let text)): return UInt32(text).map(word)
        case (.flag, _): return word(value.truth ? 1 : 0)
        case (.date, .date(let time)): return Data(zulu(time).utf8) + [0]
        case (.authentication, .string(let text)): return Data((Array(text.utf8) + [0x20, 0x20, 0x20, 0x20]).prefix(4))
        default: return nil
        }
    }

    /// The name and value of an attribute that a program gives as bytes, or nil if it can't be set so.
    public static func value(_ tag: UInt32, _ bytes: Data) -> (name: String, value: ItemValue)? {
        let name = FourCharacters.text(tag)
        let value: ItemValue? = switch layout(name) {
        case .text: .string(String(decoding: trimmed(bytes), as: UTF8.self))
        case .bytes: .data(bytes)
        case .code: number(bytes).map { name == "ptcl" ? .string(FourCharacters.text(UInt32(truncatingIfNeeded: $0))) : .number($0) }
        case .number: number(bytes).map { .number($0) }
        case .flag: number(bytes).map { .flag($0 != 0) }
        case .date: nil
        case .authentication: .string(String(decoding: bytes.prefix(4), as: UTF8.self))
        }
        return value.map { (name, $0) }
    }

    /// Whether an item has an attribute with a value that is given as bytes.
    public static func matches(_ item: KeychainItem, _ tag: UInt32, _ wanted: Data) -> Bool {
        let name = FourCharacters.text(tag), layout = layout(name)
        // Zero is any protocol and any way to authenticate.
        if name == "ptcl" || layout == .authentication, number(wanted) == 0 { return true }
        guard let present = bytes(item, tag) else { return false }
        switch layout {
        case .text, .bytes: return trimmed(present) == trimmed(wanted)
        case .code, .number, .flag: return number(present) == number(wanted)
        case .authentication: return present == wanted.prefix(4)
        case .date:
            // Or the seconds since 1904.
            if wanted.count == 4 || wanted.count == 8, let seconds = number(wanted) { return present.prefix(15) == Data(zulu(Double(seconds) - 3_061_152_000).utf8) }
            return present.prefix(15) == wanted.prefix(15)
        }
    }
}
