import Foundation
import MediaCore

/// The parts of a QuickTime movie's header the engine neither reads nor writes: what the
/// movie prefers when it is played, its poster and preview, and where, in front of what,
/// and how loud each track is.
///
/// The QuickTime File Format specification gives the layout. Fields are read from the movie
/// atom, and written over the ones a finished file has, which keeps every size as it is but
/// for the names of tracks, which are added to it.
struct MovieAtoms {
    struct Movie: Equatable {
        var creation: Date?
        var modification: Date?
        var timeScale: Int64 = 600
        var preferredRate = 1.0
        var preferredVolume = 1.0
        var previewStart: Int64 = 0
        var previewDuration: Int64 = 0
        var poster: Int64 = 0
        var selectionStart: Int64 = 0
        var selectionDuration: Int64 = 0
        var current: Int64 = 0
        /// Whether the file asks not to be saved over.
        var forbidsSaving = false
    }

    struct Track: Equatable {
        var isEnabled = true
        var usage: MovieTrack.Usage = .all
        var creation: Date?
        var modification: Date?
        var id = 0
        var layer = 0
        var alternateGroup = 0
        var volume = 1.0
        var matrix = MovieMatrix.identity
        var width = 0.0
        var height = 0.0
        var apertures: [MovieApertureMode: MovieSize] = [:]
        var mediaCreation: Date?
        var mediaModification: Date?
        var mediaScale: Int64 = 0
        var quality = 0
        /// The media handler's type, such as `vide`.
        var handler = ""
        /// Width over height of a pixel, and the clean part of the picture, from the first
        /// description of the samples.
        var pixelAspect: Double?
        var clean: MovieSize?
        /// Its name, to be written in its user data. It is read with the rest of that.
        var name: String?
    }

    var movie = Movie()
    var tracks: [Track] = []

    // MARK: Reading

    /// Nil when the bytes have no movie atom at their top level.
    init?(_ source: any ByteSource) {
        guard let (_, bytes) = Self.movieAtom(of: source) else { return nil }
        self.init(movieAtom: bytes)
    }

    init?(movieAtom bytes: [UInt8]) {
        guard let whole = Self.atoms(in: bytes, bytes.indices).first, whole.type == "moov" else { return nil }
        for atom in Self.atoms(in: bytes, whole.body) {
            switch atom.type {
            case "mvhd": readMovieHeader(Fields(bytes, atom.body))
            case "udta": movie.forbidsSaving = Self.forbidsSaving(bytes, atom.body)
            case "trak": tracks.append(Self.track(bytes, atom.body))
            default: break
            }
        }
    }

    /// Where the movie atom is, and its bytes, header and all.
    static func movieAtom(of source: any ByteSource) -> (offset: Int64, bytes: [UInt8])? {
        guard let end = source.count else { return nil }
        var offset: Int64 = 0
        while offset + 8 <= end, let header = source.bytes(at: offset, count: 8) {
            var size = Int64(Fields(header, 0..<8).number(at: 0, 4))
            if size == 1, let wide = source.bytes(at: offset + 8, count: 8) { size = Int64(clamping: Fields(wide, 0..<8).number(at: 0, 8)) }
            if size == 0 { size = end - offset }
            guard size >= 8, size <= end - offset, header[4..<8].allSatisfy({ $0 >= 0x20 }) else { return nil }
            if header[4..<8].elementsEqual("moov".utf8) {
                guard size < 1 << 30, let bytes = source.bytes(at: offset, count: Int(size)) else { return nil }
                return (offset, bytes)
            }
            offset += size
        }
        return nil
    }

    private mutating func readMovieHeader(_ fields: Fields) {
        let wide = fields.version == 1, base = wide ? 20 : 12
        movie.creation = Date(quickTimeSeconds: wide ? fields.number(at: 4, 8) : fields.number(at: 4, 4))
        movie.modification = Date(quickTimeSeconds: wide ? fields.number(at: 12, 8) : fields.number(at: 8, 4))
        movie.timeScale = max(Int64(fields.number(at: base, 4)), 1)
        let rest = base + (wide ? 12 : 8)
        movie.preferredRate = fields.fixed(at: rest, 4)
        movie.preferredVolume = fields.fixed(at: rest + 4, 2)
        let times = (0..<6).map { Int64(fields.number(at: rest + 52 + $0 * 4, 4)) }
        (movie.previewStart, movie.previewDuration, movie.poster) = (times[0], times[1], times[2])
        (movie.selectionStart, movie.selectionDuration, movie.current) = (times[3], times[4], times[5])
    }

    private static func forbidsSaving(_ bytes: [UInt8], _ range: Range<Int>) -> Bool {
        atoms(in: bytes, range).contains { atom in
            atom.type == "nsav" && Fields(bytes, atom.body).number(at: 0, min(atom.body.count, 8)) == 1
        }
    }

    private static func track(_ bytes: [UInt8], _ range: Range<Int>) -> Track {
        var track = Track()
        for atom in atoms(in: bytes, range) {
            switch atom.type {
            case "tkhd":
                let fields = Fields(bytes, atom.body), wide = fields.version == 1
                let flags = fields.number(at: 1, 3)
                track.isEnabled = flags & 1 != 0
                track.usage = MovieTrack.Usage(rawValue: Int(flags >> 1) & 7)
                track.creation = Date(quickTimeSeconds: wide ? fields.number(at: 4, 8) : fields.number(at: 4, 4))
                track.modification = Date(quickTimeSeconds: wide ? fields.number(at: 12, 8) : fields.number(at: 8, 4))
                track.id = Int(fields.number(at: wide ? 20 : 12, 4))
                let rest = wide ? 44 : 32
                track.layer = Int(Int16(truncatingIfNeeded: fields.number(at: rest, 2)))
                track.alternateGroup = Int(fields.number(at: rest + 2, 2))
                track.volume = fields.fixed(at: rest + 4, 2)
                track.matrix = MovieMatrix(
                    a: fields.fixed(at: rest + 8, 4), b: fields.fixed(at: rest + 12, 4), c: fields.fixed(at: rest + 20, 4),
                    d: fields.fixed(at: rest + 24, 4), x: fields.fixed(at: rest + 32, 4), y: fields.fixed(at: rest + 36, 4)
                )
                track.width = fields.fixed(at: rest + 44, 4)
                track.height = fields.fixed(at: rest + 48, 4)
            case "tapt":
                for part in atoms(in: bytes, atom.body) {
                    let modes: [String: MovieApertureMode] = ["clef": .clean, "prof": .production, "enof": .encodedPixels]
                    guard let mode = modes[part.type] else { continue }
                    let fields = Fields(bytes, part.body)
                    track.apertures[mode] = MovieSize(width: fields.fixed(at: 4, 4), height: fields.fixed(at: 8, 4))
                }
            case "mdia": readMedia(bytes, atom.body, into: &track)
            default: break
            }
        }
        return track
    }

    private static func readMedia(_ bytes: [UInt8], _ range: Range<Int>, into track: inout Track) {
        for atom in atoms(in: bytes, range) {
            let fields = Fields(bytes, atom.body)
            switch atom.type {
            case "mdhd":
                let wide = fields.version == 1
                track.mediaCreation = Date(quickTimeSeconds: wide ? fields.number(at: 4, 8) : fields.number(at: 4, 4))
                track.mediaModification = Date(quickTimeSeconds: wide ? fields.number(at: 12, 8) : fields.number(at: 8, 4))
                track.mediaScale = Int64(fields.number(at: wide ? 20 : 12, 4))
                track.quality = Int(fields.number(at: wide ? 34 : 22, 2))
            case "hdlr":
                track.handler = QTKitPrivate.FourCharacterCode.text(UInt32(fields.number(at: 8, 4)))
            case "minf":
                guard let table = self.atoms(in: bytes, atom.body).first(where: { $0.type == "stbl" }),
                      let descriptions = self.atoms(in: bytes, table.body).first(where: { $0.type == "stsd" }) else { continue }
                readDescription(bytes, descriptions.body, into: &track)
            default: break
            }
        }
    }

    /// What the first video sample description says of the shape of its pixels.
    private static func readDescription(_ bytes: [UInt8], _ range: Range<Int>, into track: inout Track) {
        guard track.handler == "vide" || track.handler.isEmpty, range.count > 8,
              let entry = atoms(in: bytes, range.lowerBound + 8..<range.upperBound).first, entry.body.count > 78 else { return }
        for atom in atoms(in: bytes, entry.body.lowerBound + 78..<entry.body.upperBound) {
            let fields = Fields(bytes, atom.body)
            switch atom.type {
            case "pasp" where fields.number(at: 0, 4) > 0 && fields.number(at: 4, 4) > 0:
                track.pixelAspect = Double(fields.number(at: 0, 4)) / Double(fields.number(at: 4, 4))
            case "clap" where fields.number(at: 4, 4) > 0 && fields.number(at: 12, 4) > 0:
                track.clean = MovieSize(width: Double(fields.number(at: 0, 4)) / Double(fields.number(at: 4, 4)),
                                        height: Double(fields.number(at: 8, 4)) / Double(fields.number(at: 12, 4)))
            default: break
            }
        }
    }

    // MARK: Writing

    /// Puts these fields in a finished movie atom, over those it has. Its tracks are taken
    /// in order; any after the last here are left as they are.
    ///
    /// A time that needs more than 32 bits, which few of these have room for, is left out.
    func write(into bytes: inout [UInt8]) {
        guard let whole = Self.atoms(in: bytes, bytes.indices).first, whole.type == "moov" else { return }
        var remaining = tracks[...]
        for atom in Self.atoms(in: bytes, whole.body) {
            if atom.type == "mvhd" { writeMovieHeader(&bytes, atom.body) }
            if atom.type == "trak", let track = remaining.popFirst() { Self.write(track, &bytes, atom.body) }
        }
    }

    private func writeMovieHeader(_ bytes: inout [UInt8], _ range: Range<Int>) {
        var fields = FieldWriter(range)
        let wide = Fields(bytes, range).version == 1
        fields.write(dates: movie.creation, movie.modification, wide: wide, to: &bytes)
        let scale = Int64(Fields(bytes, range).number(at: wide ? 20 : 12, 4)), rest = wide ? 32 : 20
        fields.write(fixed: movie.preferredRate, at: rest, 4, to: &bytes)
        fields.write(fixed: movie.preferredVolume, at: rest + 4, 2, to: &bytes)
        // The writer's own time scale is the file's.
        let times = [movie.previewStart, movie.previewDuration, movie.poster, movie.selectionStart, movie.selectionDuration, movie.current]
        for (index, time) in times.enumerated() {
            let converted = MovieTime(value: time, scale: movie.timeScale).scaled(to: scale).value
            fields.write(UInt64(UInt32(exactly: converted) ?? 0), at: rest + 52 + index * 4, 4, to: &bytes)
        }
    }

    private static func write(_ track: Track, _ bytes: inout [UInt8], _ range: Range<Int>) {
        for atom in atoms(in: bytes, range) {
            var fields = FieldWriter(atom.body)
            let wide = Fields(bytes, atom.body).version == 1
            switch atom.type {
            case "tkhd":
                fields.write(UInt64(track.isEnabled ? 1 : 0) | UInt64(track.usage.rawValue) << 1, at: 1, 3, to: &bytes)
                fields.write(dates: track.creation, track.modification, wide: wide, to: &bytes)
                let rest = wide ? 44 : 32
                fields.write(UInt64(UInt16(bitPattern: Int16(clamping: track.layer))), at: rest, 2, to: &bytes)
                fields.write(UInt64(UInt16(clamping: track.alternateGroup)), at: rest + 2, 2, to: &bytes)
                fields.write(fixed: track.volume, at: rest + 4, 2, to: &bytes)
                let matrix = track.matrix
                for (offset, value) in [(8, matrix.a), (12, matrix.b), (20, matrix.c), (24, matrix.d), (32, matrix.x), (36, matrix.y)] {
                    fields.write(fixed: value, at: rest + offset, 4, to: &bytes)
                }
                fields.write(fixed: track.width, at: rest + 44, 4, to: &bytes)
                fields.write(fixed: track.height, at: rest + 48, 4, to: &bytes)
            case "mdia":
                guard let header = atoms(in: bytes, atom.body).first(where: { $0.type == "mdhd" }) else { continue }
                fields = FieldWriter(header.body)
                let wide = Fields(bytes, header.body).version == 1
                fields.write(dates: track.mediaCreation, track.mediaModification, wide: wide, to: &bytes)
                fields.write(UInt64(UInt16(clamping: track.quality)), at: wide ? 34 : 22, 2, to: &bytes)
            default: break
            }
        }
    }

    /// Puts the tracks' names in their user data, which makes the atom longer: only one at a
    /// file's end has the room.
    func writeNames(into bytes: inout [UInt8]) {
        guard tracks.contains(where: { $0.name != nil }), let whole = Self.atoms(in: bytes, bytes.indices).first, whole.type == "moov",
              whole.body.lowerBound == 8 else { return }
        let found = Self.atoms(in: bytes, whole.body).filter { $0.type == "trak" }
        // From the last, so that those before stay where they are.
        for (track, atom) in zip(tracks, found).reversed() {
            guard let name = track.name, !name.isEmpty else { continue }
            let text = Array(name.utf8)
            func grow(_ body: Range<Int>, by count: Int) {
                var size = FieldWriter(body.lowerBound - 8..<body.lowerBound)
                size.write(UInt64(body.count + 8 + count), at: 0, 4, to: &bytes)
            }
            let named = Self.number(text.count + 8) + Array("name".utf8) + text
            var added = named.count
            if let data = Self.atoms(in: bytes, atom.body).first(where: { $0.type == "udta" }) {
                // First, as a zero may end the others.
                grow(data.body, by: added)
                bytes.insert(contentsOf: named, at: data.body.lowerBound)
            } else {
                added += 8
                bytes.insert(contentsOf: Self.number(added) + Array("udta".utf8) + named, at: atom.body.upperBound)
            }
            grow(atom.body, by: added)
        }
        bytes.replaceSubrange(0..<4, with: Self.number(bytes.count))
    }

    private static func number(_ value: Int, _ count: Int = 4) -> [UInt8] {
        (0..<count).reversed().map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
    }

    /// A movie file with nothing in it: a type atom, and a movie atom with only its header.
    static func emptyMovie(_ movie: Movie) -> [UInt8] {
        func atom(_ type: String, _ body: [UInt8]) -> [UInt8] { number(body.count + 8) + Array(type.utf8) + body }
        let matrix = [1 << 16, 0, 0, 0, 1 << 16, 0, 0, 0, 1 << 30].flatMap { number($0) }
        let header = [UInt8](repeating: 0, count: 12) + number(Int(clamping: movie.timeScale)) + [UInt8](repeating: 0, count: 20) + matrix
            + [UInt8](repeating: 0, count: 24) + number(1)
        var atoms = MovieAtoms(movie: movie)
        atoms.tracks = []
        var whole = atom("moov", atom("mvhd", header))
        atoms.write(into: &whole)
        return atom("ftyp", Array("qt  ".utf8) + number(0x200) + Array("qt  ".utf8)) + whole
    }

    init(movie: Movie = Movie()) { self.movie = movie }

    // MARK: Bytes

    /// The atoms one after another in a range: their types, and where their contents are.
    private static func atoms(in bytes: [UInt8], _ range: Range<Int>) -> [(type: String, body: Range<Int>)] {
        var found: [(String, Range<Int>)] = []
        var offset = range.lowerBound
        while offset + 8 <= range.upperBound {
            let header = Fields(bytes, offset..<range.upperBound)
            var size = header.number(at: 0, 4), start = 8
            if size == 1 { (size, start) = (header.number(at: 8, 8), 16) }
            if size == 0 { size = UInt64(range.upperBound - offset) }
            guard size >= UInt64(start), size <= UInt64(range.upperBound - offset) else { break }
            found.append((String(decoding: bytes[offset + 4..<offset + 8], as: UTF8.self), offset + start..<offset + Int(size)))
            offset += Int(size)
        }
        return found
    }

    /// Big-endian fields of an atom's contents. One outside them reads as zero.
    private struct Fields {
        private let bytes: ArraySlice<UInt8>

        init(_ bytes: [UInt8], _ range: Range<Int>) { self.bytes = bytes[range] }

        var version: Int { Int(number(at: 0, 1)) }

        func number(at offset: Int, _ count: Int) -> UInt64 {
            let first = bytes.startIndex + offset
            guard first + count <= bytes.endIndex else { return 0 }
            return bytes[first..<first + count].reduce(0) { $0 << 8 | UInt64($1) }
        }

        /// A signed number with half its bits after the point.
        func fixed(at offset: Int, _ count: Int) -> Double {
            let raw = number(at: offset, count)
            return count == 2 ? Double(Int16(truncatingIfNeeded: raw)) / 256 : Double(Int32(truncatingIfNeeded: raw)) / 65536
        }
    }

    private struct FieldWriter {
        private let range: Range<Int>

        init(_ range: Range<Int>) { self.range = range }

        mutating func write(_ value: UInt64, at offset: Int, _ count: Int, to bytes: inout [UInt8]) {
            let first = range.lowerBound + offset
            guard first + count <= range.upperBound else { return }
            for index in 0..<count { bytes[first + index] = UInt8(truncatingIfNeeded: value >> UInt64((count - 1 - index) * 8)) }
        }

        mutating func write(fixed value: Double, at offset: Int, _ count: Int, to bytes: inout [UInt8]) {
            let scaled = (value * (count == 2 ? 256 : 65536)).rounded()
            let raw = count == 2 ? UInt64(UInt16(bitPattern: Int16(min(max(scaled, -32768), 32767))))
                : UInt64(UInt32(bitPattern: Int32(min(max(scaled, -2_147_483_648), 2_147_483_647))))
            write(raw, at: offset, count, to: &bytes)
        }

        mutating func write(dates creation: Date?, _ modification: Date?, wide: Bool, to bytes: inout [UInt8]) {
            let width = wide ? 8 : 4
            for (index, date) in [creation, modification].enumerated() {
                guard let seconds = date?.quickTimeSeconds, wide || seconds <= UInt64(UInt32.max) else { continue }
                write(seconds, at: 4 + index * width, width, to: &bytes)
            }
        }
    }
}
