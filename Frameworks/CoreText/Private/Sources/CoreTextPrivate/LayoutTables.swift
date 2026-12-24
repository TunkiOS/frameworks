// What a face's layout tables say: the features it has, and how it is set from top
// to bottom.

extension FontTables {
    /// The tags of the features in GSUB and GPOS, with the name a stylistic set or character variant gives itself.
    var layoutFeatures: [String: String?] {
        var features: [String: String?] = [:]
        for name in ["GSUB", "GPOS"] {
            guard let table = table(name), let list = table.u16(6), let count = table.u16(list) else { continue }
            for index in 0 ..< count {
                let record = list + 2 + index * 6
                guard let tag = table.tag(record), let offset = table.u16(record + 4) else { continue }
                var own: String?
                if tag.hasPrefix("ss") || tag.hasPrefix("cv"), let parameters = table.u16(list + offset), parameters != 0 {
                    // The first value is the version of a set's parameters, or the format of a variant's.
                    own = table.u16(list + offset + parameters + 2).flatMap { self.name($0)?.string }
                }
                if let known = features[tag], known != nil { continue }
                features[tag] = .some(own)
            }
        }
        return features
    }

    /// The feature types of an AAT font, from its feat table.
    var typedFeatures: [FontFeatures.FeatureType] {
        guard let feat = table("feat"), let count = feat.u16(4) else { return [] }
        return (0 ..< count).compactMap { index in
            let record = 12 + index * 12
            guard let identifier = feat.u16(record), let settings = feat.u16(record + 2), let offset = feat.u32(record + 4).map(Int.init),
                  let flags = feat.u16(record + 8), let name = feat.u16(record + 10).flatMap({ self.name($0) })?.string else { return nil }
            let isExclusive = flags & 0x8000 != 0, defaultIndex = flags & 0x4000 != 0 ? flags & 0xFF : 0
            // Which of the features that may be on together are, without a choice, no font says.
            let usual = [1: 2, 11: 0, 14: 8, 128: 0][identifier]
            let selectors = (0 ..< settings).compactMap { setting -> FontFeatures.Selector? in
                guard let selector = feat.u16(offset + setting * 4), let name = feat.u16(offset + setting * 4 + 2).flatMap({ self.name($0) })?.string else { return nil }
                return .init(identifier: selector, name: name, isDefault: isExclusive ? setting == defaultIndex : selector == usual)
            }.sorted { ($0.identifier ?? 0) < ($1.identifier ?? 0) }
            return .init(identifier: identifier, name: name, isExclusive: isExclusive, selectors: selectors)
        }
    }

    /// The box of a glyph's outline that glyf gives, with no size for a glyph that has none; nil for a face without the table, or on axes.
    func outlineBox(_ glyph: Int) -> GlyphBounds? {
        guard axes.isEmpty, let glyf = table("glyf"), let loca = table("loca"), let isLong = table("head")?.i16(50).map({ $0 != 0 }) else { return nil }
        func start(_ glyph: Int) -> Int? { isLong ? loca.u32(glyph * 4).map(Int.init) : loca.u16(glyph * 2).map { $0 * 2 } }
        guard let from = start(glyph), let to = start(glyph + 1) else { return nil }
        guard to > from, let left = glyf.i16(from + 2), let bottom = glyf.i16(from + 4), let right = glyf.i16(from + 6), let top = glyf.i16(from + 8) else {
            return GlyphBounds(left: 0, bottom: 0, right: 0, top: 0)
        }
        // A glyph starts as far from its origin as hmtx says, wherever its points are.
        let start = horizontalBearing(glyph) ?? left
        return GlyphBounds(left: Double(start), bottom: Double(bottom), right: Double(start + right - left), top: Double(top))
    }

    /// Whether the usual ligatures of its morx table are for horizontal text alone.
    var hasOnlyHorizontalLigatures: Bool {
        guard let morx = table("morx"), let chains = morx.u32(4) else { return false }
        var chain = 8, found = false
        for _ in 0 ..< min(chains, 64) {
            guard let length = morx.u32(chain + 4), let features = morx.u32(chain + 8), let subtables = morx.u32(chain + 12), length > 0 else { return false }
            // Which flag turns common ligatures (1) on (2).
            guard let ligatures = (0 ..< min(Int(features), 1024)).map({ chain + 16 + $0 * 12 }).first(where: { morx.u16($0) == 1 && morx.u16($0 + 2) == 2 }).flatMap({ morx.u32($0 + 4) }) else { chain += Int(length); continue }
            var subtable = chain + 16 + Int(features) * 12
            for _ in 0 ..< min(subtables, 1024) {
                guard let size = morx.u32(subtable), let coverage = morx.u32(subtable + 4), let flags = morx.u32(subtable + 8), size > 0 else { return false }
                if flags & ligatures != 0 {
                    // One of these bits is for vertical text alone, and the other for both.
                    if coverage & 0xA000_0000 != 0 { return false }
                    found = true
                }
                subtable += Int(size)
            }
            chain += Int(length)
        }
        return found
    }

    /// Whether its outlines are PostScript ones.
    var isCompact: Bool { table("CFF ") != nil || table("CFF2") != nil }

    /// Whether its glyphs are drawn so that the middle of a line of vertical text is at their origins.
    var isCenteredForVerticalText: Bool { (table("head")?.u16(16) ?? 0) & 0x20 != 0 }

    /// How far a glyph moves the pen, from hmtx, before any axis changes that.
    func horizontalAdvance(_ glyph: Int) -> Int? {
        guard let hmtx = table("hmtx"), let count = table("hhea")?.u16(34), count > 0 else { return nil }
        return hmtx.u16(min(glyph, count - 1) * 4)
    }

    /// How far to the right of its origin a glyph starts, from hmtx.
    private func horizontalBearing(_ glyph: Int) -> Int? {
        guard let hmtx = table("hmtx"), let count = table("hhea")?.u16(34), count > 0 else { return nil }
        return hmtx.i16(glyph < count ? glyph * 4 + 2 : count * 4 + (glyph - count) * 2)
    }

    /// How far the next glyph is below one, from vmtx; nil for a face not made to be set that way.
    func verticalAdvance(_ glyph: Int) -> (advance: Int, bearing: Int)? {
        guard let vmtx = table("vmtx"), let count = table("vhea")?.u16(34), count > 0, let advance = vmtx.u16(min(glyph, count - 1) * 4),
              let bearing = vmtx.i16(glyph < count ? glyph * 4 + 2 : count * 4 + (glyph - count) * 2) else { return nil }
        return (advance, bearing)
    }

    /// The height of a glyph's vertical origin, from VORG.
    func verticalOrigin(_ glyph: Int) -> Int? {
        guard let vorg = table("VORG"), let common = vorg.i16(4), let count = vorg.u16(6) else { return nil }
        return (0 ..< count).first { vorg.u16(8 + $0 * 4) == glyph }.flatMap { vorg.i16(10 + $0 * 4) } ?? common
    }

    /// The heights lines are set at from top to bottom without vmtx: OS/2's typographic ones, else the face's own.
    var typographicHeights: (ascent: Int, descent: Int) {
        guard let os2 = table("OS/2"), let ascent = os2.i16(68), let descent = os2.i16(70), ascent != 0 || descent != 0 else {
            return (metrics.ascent, metrics.descent)
        }
        return (ascent, -descent)
    }
}
