// How HIThemeGetTextDimensions sizes text, apart from the font engine that
// measures it: which fonts it takes, how lines stack and round, and what it
// answers for errors.
//
// Recorded by calling the system's HIToolbox on macOS 27.0.1 (arm64), and
// pinned by ThemeTextTests and the ThemeTextABI fixture.

public enum ThemeText {

    /// What a theme font ID asks of the call.
    public enum Font: Equatable, Sendable {
        /// A Core Text UI font of this CTFontUIFontType.
        case ui(Int32)
        /// kThemeCurrentPortFont: there is no QuickDraw port to take a font
        /// from, so the call answers memFullErr with zero dimensions.
        case currentPort
        /// paramErr, with nothing written.
        case unknown
    }

    public static func font(_ id: UInt16) -> Font {
        if id == 200 { return .currentPort }
        let type = ThemeMetrics.uiFontType(id)
        return type == -1 || id >= 1000 ? .unknown : .ui(type)
    }

    /// One laid-out line's measures, as the font engine gives them.
    public struct Line: Sendable {
        public var width: Double
        public var ascent: Double
        public var descent: Double
        public var leading: Double

        public init(width: Double, ascent: Double, descent: Double, leading: Double) {
            self.width = width
            self.ascent = ascent
            self.descent = descent
            self.leading = leading
        }
    }

    /// The width, height and first baseline of the lines, each rounded up
    /// to a whole point. No lines measure zero.
    public static func dimensions(of lines: [Line]) -> (width: Double, height: Double, baseline: Double) {
        guard let first = lines.first else { return (0, 0, 0) }
        let width = lines.map(\.width).max() ?? 0
        let lineHeight = (first.ascent + first.descent + first.leading).rounded(.up)
        return (width.rounded(.up), lineHeight * Double(lines.count), first.ascent.rounded(.up))
    }
}
