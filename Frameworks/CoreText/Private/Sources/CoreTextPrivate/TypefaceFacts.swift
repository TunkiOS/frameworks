import SwiftTextFont

extension Typeface {
    /// What a face's tables and name say of its size and lines, found once.
    struct Facts: Sendable {
        /// Its own PostScript name, wherever it is on its axes.
        let postScriptName: String
        /// How many units make the font's size.
        let unitsPerEm: Double
        /// What lines need, in units, before a font's size and matrix.
        let heights: (ascent: Double, descent: Double, gap: Double)
        /// Whether letters are set closer or further apart by the font's size.
        let isTracked: Bool
        /// Whether it is the font of user interfaces.
        let isInterface: Bool
        /// Whether it is one of the Mac's oldest fonts, whose lines are taller.
        let hasTallLines: Bool

        init(_ tables: FontTables, at location: Location) {
            let name = tables.postScriptName ?? "", units = Double(tables.unitsPerEm)
            (postScriptName, unitsPerEm) = (name, units)
            heights = Facts.heights(tables, name: name, units: units)
            isTracked = Facts.isTracked(name)
            isInterface = name.hasPrefix(".SFNS")
            hasTallLines = location.isOfSystem && ["Helvetica", "Times", "Courier", "Palatino", "Symbol"].contains(tables.family)
        }

        // QUIRK: the ideographs that stand in for the system's font are as high as that is, and none made for it but Thai and Korean leaves a gap. Observed on
        // macOS 27.0.1 with CTFontGetAscent, CTFontGetDescent and CTFontGetLeading; checkSystemFallback pins it. Such a font opened from its file has its own
        // heights there, which this can't tell apart.
        private static func heights(_ tables: FontTables, name: String, units: Double) -> (Double, Double, Double) {
            if [".PingFangUIText", ".CJKSymbolsFallback", ".HiraKakuInterface"].contains(where: name.hasPrefix) { return (units * 1980 / 2048, units * 432 / 2048, 0) }
            let isCompact = tables.isCompact, metrics = tables.metrics
            /// A height for lines as the system keeps it.
            // QUIRK: as a part of the font's size, it is in 65536ths; in a font with compact outlines a unit is instead, in 2^26ths. Observed on macOS 27.0.1
            // with CTFontGetAscent, CTFontGetDescent and CTFontGetLeading for 2,100 fonts and places on their axes; checkKeptHeights pins it.
            func kept(_ height: Int) -> Double {
                if isCompact { return Double(height) * units * (67_108_864 / units).rounded() / 67_108_864 }
                return (Double(height) / units * 65536).rounded() / 65536 * units
            }
            return (kept(metrics.ascent), kept(metrics.descent), name.hasPrefix(".SFArabic") ? 0 : kept(metrics.lineGap))
        }

        /// QUIRK: only the fonts of user interfaces are, and those that stand in for them, though others have the table for it. Observed on macOS 27.0.1,
        /// where the advances of Hoefler Text, Apple Chancery and PingFang SC grow with their sizes; checkTracking and checkSystemFallback pin it.
        private static func isTracked(_ name: String) -> Bool {
            guard name.hasPrefix("."), !name.hasPrefix(".SFNSMono") else { return false }
            return [".SF", ".NewYork", ".PingFangUI", ".CJKSymbolsFallback"].contains(where: name.hasPrefix)
        }
    }
}
