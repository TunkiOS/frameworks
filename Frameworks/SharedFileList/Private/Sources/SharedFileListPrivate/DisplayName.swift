/// The name an item is shown under when it was given none.
public enum DisplayName {
    /// A name read from an address: the last part of its path with any percent escapes undone, else its host,
    /// else the whole address.
    public static func fallback(forAddress address: String) -> String {
        var rest = Substring(address)
        if let end = rest.firstIndex(where: { $0 == "?" || $0 == "#" }) { rest = rest[..<end] }
        var host: Substring = ""
        if let scheme = rest.range(of: "://") {
            rest = rest[scheme.upperBound...]
            let slash = rest.firstIndex(of: "/") ?? rest.endIndex
            host = rest[..<slash]
            if let at = host.lastIndex(of: "@") { host = host[host.index(after: at)...] }
            rest = rest[slash...]
        } else if let colon = rest.firstIndex(of: ":"), !rest[..<colon].contains("/") {
            rest = rest[rest.index(after: colon)...]
        }
        if let part = rest.split(separator: "/").last {
            return unescaped(part)
        }
        return host.isEmpty ? address : String(host)
    }

    /// Text with each "%XX" replaced by the byte it stands for. A broken escape is left as it is written.
    static func unescaped(_ text: Substring) -> String {
        var bytes: [UInt8] = []
        var source = Array(text.utf8)[...]
        while let byte = source.popFirst() {
            if byte == UInt8(ascii: "%"), source.count >= 2, source.prefix(2).allSatisfy(\.isHexDigit),
               let value = UInt8(String(decoding: source.prefix(2), as: UTF8.self), radix: 16) {
                bytes.append(value)
                source = source.dropFirst(2)
            } else {
                bytes.append(byte)
            }
        }
        return String(decoding: bytes, as: UTF8.self)
    }
}

extension UInt8 {
    fileprivate var isHexDigit: Bool {
        (UInt8(ascii: "0")...UInt8(ascii: "9")).contains(self) || (UInt8(ascii: "a")...UInt8(ascii: "f")).contains(self | 0x20)
    }
}

extension Substring {
    fileprivate func range(of text: String) -> Range<Index>? {
        var start = startIndex
        while start < endIndex {
            if self[start...].hasPrefix(text) { return start..<index(start, offsetBy: text.count) }
            start = index(after: start)
        }
        return nil
    }
}
