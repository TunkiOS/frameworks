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
        return (ascent, abs(descent))
    }
}
