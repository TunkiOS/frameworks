/// What a bank of sounds says of itself: its name and those of its instruments. It may be of the DLS kind or of the SF2 kind.
public struct SoundBankFile {
    public struct Program: Equatable, Sendable {
        public var name: String, bankHigh: Int, bankLow: Int, number: Int
        public init(name: String, bankHigh: Int, bankLow: Int, number: Int) { (self.name, self.bankHigh, self.bankLow, self.number) = (name, bankHigh, bankLow, number) }
    }
    public private(set) var name = "", programs: [Program] = []

    private struct Chunk { var id: String, start: Int, end: Int }
    private static func chunks(_ bytes: [UInt8], _ start: Int, _ end: Int) -> [Chunk] {
        var out: [Chunk] = [], at = start
        while at + 8 <= end {
            let size = Int(value(bytes, at: at + 4, as: UInt32.self).littleEndian)
            out.append(Chunk(id: String(decoding: bytes[at..<at + 4], as: UTF8.self), start: at + 8, end: min(end, at + 8 + size)))
            at += 8 + size + size % 2
        }
        return out
    }
    /// The chunks in a list, if it is of some kind.
    private static func list(_ bytes: [UInt8], _ chunk: Chunk, _ kind: String) -> [Chunk]? {
        guard chunk.id == "LIST", chunk.end - chunk.start >= 4, String(decoding: bytes[chunk.start..<chunk.start + 4], as: UTF8.self) == kind else { return nil }
        return chunks(bytes, chunk.start + 4, chunk.end)
    }
    private static func text(_ bytes: [UInt8], _ start: Int, _ end: Int) -> String { String(bytes[start..<end].prefix { $0 != 0 }.map { Character(UnicodeScalar($0)) }) }

    public init(_ bytes: [UInt8]) throws {
        guard bytes.count >= 12, bytes.starts(with: Array("RIFF".utf8)) else { throw AudioError(-43) }
        let kind = String(decoding: bytes[8..<12], as: UTF8.self), all = Self.chunks(bytes, 12, bytes.count)
        guard kind == "DLS " || kind == "sfbk" else { throw AudioError(-43) }
        for chunk in all {
            if let info = Self.list(bytes, chunk, "INFO"), let name = info.first(where: { $0.id == "INAM" }) { self.name = Self.text(bytes, name.start, name.end) }
            for instrument in Self.list(bytes, chunk, "lins") ?? [] {
                guard let parts = Self.list(bytes, instrument, "ins "), let head = parts.first(where: { $0.id == "insh" }), head.end - head.start >= 12 else { continue }
                let bank: UInt32 = value(bytes, at: head.start + 4), number: UInt32 = value(bytes, at: head.start + 8)
                let name = parts.lazy.compactMap { Self.list(bytes, $0, "INFO")?.first { $0.id == "INAM" } }.first.map { Self.text(bytes, $0.start, $0.end) } ?? ""
                // The top bit says that it's a drum kit, which has a bank of its own.
                let isDrums = bank & 0x8000_0000 != 0
                programs.append(Program(name: name, bankHigh: isDrums ? 120 : 121, bankLow: Int(bank >> 8 & 127), number: Int(number & 127)))
            }
            for part in Self.list(bytes, chunk, "pdta") ?? [] where part.id == "phdr" {
                // The last one only says where the others end.
                for at in stride(from: part.start, to: part.end - 2 * 38 + 1, by: 38) {
                    let number: UInt16 = value(bytes, at: at + 20), bank: UInt16 = value(bytes, at: at + 22)
                    programs.append(Program(name: Self.text(bytes, at, at + 20), bankHigh: bank == 128 ? 120 : 121, bankLow: bank == 128 ? 0 : Int(bank & 127), number: Int(number & 127)))
                }
            }
        }
    }
}
