// What the blur styles and vibrancy styles are made of: how far a backdrop is
// blurred, how its colors change, and the grays laid over it.
//
// QUIRK: none of these numbers is documented. They were read from the layers
// of effect views and their filters on Mac Catalyst 27.0, and the colors they
// lead to compared with a rendering of the same views; pinned by
// EffectRecipesTests and runEffectDrawingTests.

/// A gray laid over what is behind it.
public struct EffectTone: Equatable, Sendable {
    /// How a tone goes over what is behind it.
    public enum Mix: Sendable {
        case over
        /// The darker, or the lighter, of the two in each color.
        case darken, lighten
    }

    public var white: Double
    public var alpha: Double
    public var mix: Mix

    public init(_ white: Double, _ alpha: Double = 1, _ mix: Mix = .over) {
        self.white = white
        self.alpha = alpha
        self.mix = mix
    }
}

/// What a blur style shows of what is behind it.
public struct BlurRecipe: Equatable, Sendable {
    /// How far the backdrop is blurred, in points.
    public var radius: Double
    /// How much stronger its colors get, or nil when they stay.
    public var saturation: Double?
    /// A gray over the backdrop before its colors change.
    public var base: EffectTone?
    /// The grays over the result, from the bottom.
    public var tones: [EffectTone]

    /// What a style shows, in an interface that is dark or not.
    public init(style: Int, dark: Bool) {
        guard VisualEffectStyles.isMaterial(style) else {
            // The adaptable traditional styles are one of the others.
            let shown = style == 4 ? (dark ? 2 : 1) : style == 5 ? (dark ? 2 : 0) : style
            self.init(radius: shown == 1 ? 30 : 20, saturation: 1.8, base: nil,
                      tones: VisualEffectStyles.overlay(shown).map { [EffectTone($0.white, $0.alpha)] } ?? [])
            return
        }
        let isDark = EffectRecipes.isDark(style, dark: dark), saturation: Double?, base: EffectTone?, tones: [EffectTone]
        switch (EffectRecipes.thickness(style), isDark) {
        case (0, false), (1, false):
            (saturation, base, tones) = (1.8, EffectTone(0.9647, 0.3), [EffectTone(0.9647, 0.18), EffectTone(0.975, 1, .darken)])
        case (2, false): (saturation, base, tones) = (2, nil, [EffectTone(0.9647, 0.6), EffectTone(0.9449, 1, .darken)])
        case (3, false): (saturation, base, tones) = (2.1, nil, [EffectTone(0.9647, 0.72), EffectTone(0.93, 1, .darken)])
        case (_, false): (saturation, base, tones) = (nil, nil, [EffectTone(0.9922, 0.8)])
        case (0, true), (1, true): (saturation, base, tones) = (1.6, nil, [EffectTone(0.1569, 0.4), EffectTone(0.0799, 1, .lighten)])
        case (2, true): (saturation, base, tones) = (2, nil, [EffectTone(0.1569, 0.6), EffectTone(0.1099, 1, .lighten)])
        case (3, true): (saturation, base, tones) = (2.2, nil, [EffectTone(0.1569, 0.7), EffectTone(0.125, 1, .lighten)])
        case (_, true): (saturation, base, tones) = (nil, nil, [EffectTone(0.2353, 0.8)])
        }
        self.init(radius: 30, saturation: saturation, base: base, tones: tones)
    }

    private init(radius: Double, saturation: Double?, base: EffectTone?, tones: [EffectTone]) {
        self.radius = radius
        self.saturation = saturation
        self.base = base
        self.tones = tones
    }
}

/// A color that a vibrancy lays over what it made of the backdrop.
public struct EffectVeil: Equatable, Sendable {
    public var red: Double, green: Double, blue: Double, alpha: Double
    public init(_ red: Double, _ green: Double, _ blue: Double, _ alpha: Double) {
        (self.red, self.green, self.blue, self.alpha) = (red, green, blue, alpha)
    }
}

/// How content over a blur takes its colors from what is behind it.
public enum VibrancyRecipe: Equatable, Sendable {
    /// Content shows in its own colors.
    case plain
    /// The backdrop burnt by a gray, or dodged by it, with a veil over that.
    case light(Double, EffectVeil)
    case dark(Double, EffectVeil)
    /// The backdrop through a color matrix, twenty numbers by rows.
    case matrix([Double])

    /// What a vibrancy style makes of content over a blur style, in an interface that is dark or not.
    public init(blurStyle: Int, style: Int, dark: Bool) {
        guard VisualEffectStyles.isMaterial(blurStyle) else {
            switch (blurStyle, dark) {
            case (0, _), (5, false): self = .light(0.2509, EffectVeil(0, 0, 0.3137, 0.05))
            case (1, _), (4, false): self = .light(0.6, EffectVeil(0, 0, 0, 0.04))
            case (2, _), (4, _), (5, _): self = .dark(0.6392, EffectVeil(0, 0, 0, 0))
            default: self = .plain
            }
            return
        }
        let thickness = EffectRecipes.thickness(blurStyle), thin = thickness < 2, chrome = thickness == 4
        if EffectRecipes.isDark(blurStyle, dark: dark) {
            switch style {
            case 1: self = thin ? .colors(1, 0.425, 0.5375) : .colors(1.5, 0.408, 0.556)
            case 2 where thin: self = .colors(1.2, 0.665, 0.3175)
            case 2, 7: self = .colors(1.7, 0.684, 0.298)
            case 3, 5: self = .colors(1.4, 0.82, 0.18)
            case 4: self = chrome ? .colors(0.75, 0.45, 0.46) : .colors(1.75, 0.5, 0.5)
            case 6: self = .colors(1.1, 0.968, 0.12)
            default: self = .plain
            }
        } else {
            switch style {
            case 1: self = thin ? .colors(1.1, 0.552, 0.0487) : .colors(2, 0.501, 0.0443)
            case 2 where thin: self = .colors(1, 0.741, 0.0195)
            case 2, 7: self = .colors(1.7, 0.722, 0.019)
            case 3, 5: self = .colors(1.4, 0.85, 0)
            case 4: self = chrome ? .colors(1.5, 0.5, 0.1) : .colors(2, 0.375, 0.0625)
            case 6: self = .colors(1.25, 1.008, -0.084)
            default: self = .plain
            }
        }
    }

    /// The matrix that multiplies how far a color is from its gray by `color`, and the gray by `gray`, and then adds
    /// `light`.
    private static func colors(_ color: Double, _ gray: Double, _ light: Double) -> VibrancyRecipe {
        // How bright red, green and blue are, by ITU-R BT.601.
        let brightness = [0.299, 0.587, 0.114]
        var numbers: [Double] = []
        for row in 0..<3 {
            for column in 0..<3 { numbers.append(brightness[column] * (gray - color) + (column == row ? color : 0)) }
            numbers += [0, light]
        }
        return .matrix(numbers + [0, 0, 0, 1, 0])
    }

    /// The gray that labels over a material are tinted with, for the style that is not vibrant; white for the others,
    /// as what is vibrant shows by its opacity alone.
    public static func contentTint(blurStyle: Int, style: Int, dark: Bool) -> EffectTone {
        guard VisualEffectStyles.isMaterial(blurStyle), style == 0 else { return EffectTone(1) }
        return EffectTone(EffectRecipes.isDark(blurStyle, dark: dark) ? 1 : 0, 0.96)
    }
}

private enum EffectRecipes {
    /// From 0, ultra thin, to 3, thick, and 4, chrome.
    static func thickness(_ material: Int) -> Int { (material - 6) % 5 }
    /// The first five materials follow the interface, the next five are light and the last five dark.
    static func isDark(_ material: Int, dark: Bool) -> Bool { material < 11 ? dark : material > 15 }
}
