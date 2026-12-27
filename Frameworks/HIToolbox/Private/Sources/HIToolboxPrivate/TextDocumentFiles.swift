// The files of MLTE's documents: which form a file's text is in, and the
// 'styl' resource that keeps a plain text file's styles. MacTextEditor.h says
// what the calls do; TextEdit's chapter of Inside Macintosh gives the
// resource's form, a style scrap's.

import GraphiteText

/// The form of the text of a document's file.
public enum TextFileForm: UInt32, Sendable {
    /// 'TEXT': a Mac OS Roman byte for each character.
    case roman = 0x5445_5854
    /// 'utxt': UTF-16.
    case unicode = 0x7574_7874

    /// The form for a file type and the encoding asked for: 0 the system's, 1 Mac OS Roman, 2 Unicode. Nil for a type
    /// whose form isn't known here, MLTE's own and rich text among them.
    public init?(fileType: UInt32, encoding: UInt32) {
        guard encoding <= 2, let form = TextFileForm(rawValue: fileType) else { return nil }
        self = encoding == 2 ? .unicode : form
    }

    /// A file's bytes as text to put in a document. UTF-16 that starts with a byte order mark is read in that order, and
    /// the mark isn't text; without one it is in this processor's. Nil for half a UTF-16 unit.
    public func text(of bytes: [UInt8]) -> [UInt8]? {
        guard self == .unicode else { return bytes }
        guard bytes.count.isMultiple(of: 2) else { return nil }
        let mark = Array(bytes.prefix(2))
        guard mark == [0xFE, 0xFF] || mark == [0xFF, 0xFE] else { return bytes }
        let isLittle = mark[0] == 0xFF
        return stride(from: 2, to: bytes.count, by: 2).flatMap { index in
            let first = UInt16(bytes[index]), second = UInt16(bytes[index + 1])
            return withUnsafeBytes(of: isLittle ? second << 8 | first : first << 8 | second) { Array($0) }
        }
    }
}

/// A 'styl' resource: how many runs there are, then for each where it starts, its line's height and ascent, and its style,
/// all big-endian.
public enum StyleResource {
    /// The resource's type, 'styl'.
    public static let type: UInt32 = 0x7374_796C
    /// The number a new one gets: the first that isn't kept for the system's own resources.
    public static let id: Int16 = 128

    private static let runSize = 20

    /// The resource for some runs. No more are kept than the count, a short, can tell.
    public static func bytes(_ runs: [TextEditStyleRun], metrics: (TextEditStyle) -> (height: Int, ascent: Int)) -> [UInt8] {
        let kept = runs.prefix(Int(Int16.max))
        var bytes: [UInt8] = []
        func add(_ value: some FixedWidthInteger) { withUnsafeBytes(of: value.bigEndian) { bytes += $0 } }
        add(Int16(kept.count))
        for run in kept {
            let line = metrics(run.style)
            add(Int32(clamping: run.start))
            add(Int16(clamping: line.height))
            add(Int16(clamping: line.ascent))
            add(run.style.font)
            add(run.style.face)
            add(UInt8(0))
            add(run.style.size)
            add(run.style.red)
            add(run.style.green)
            add(run.style.blue)
        }
        return bytes
    }

    /// The runs in a resource; nil if it is cut short, or its runs aren't in order.
    public static func runs(in bytes: [UInt8]) -> [TextEditStyleRun]? {
        func word(_ place: Int) -> UInt16 { UInt16(bytes[place]) << 8 | UInt16(bytes[place + 1]) }
        guard bytes.count >= 2 else { return nil }
        let count = Int(word(0))
        guard bytes.count >= 2 + count * runSize else { return nil }
        let runs = (0 ..< count).map { index in
            let place = 2 + index * runSize
            return TextEditStyleRun(start: Int(word(place)) << 16 | Int(word(place + 2)),
                                    style: TextEditStyle(font: Int16(bitPattern: word(place + 8)), face: bytes[place + 10],
                                                         size: Int16(bitPattern: word(place + 12)), red: word(place + 14),
                                                         green: word(place + 16), blue: word(place + 18)))
        }
        guard zip(runs, runs.dropFirst()).allSatisfy({ $0.start < $1.start }) else { return nil }
        return runs
    }
}
