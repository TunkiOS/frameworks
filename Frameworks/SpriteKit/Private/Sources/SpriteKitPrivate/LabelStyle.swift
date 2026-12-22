import SpriteCore
import SpriteGraph

/// The layout and color settings of an `SKLabelNode`, as the SDK codes them, and how they map
/// onto the engine's label.
public struct LabelStyle: Equatable, Sendable {
    /// The `SKLabelHorizontalAlignmentMode` code: center 0, left 1, right 2.
    public var horizontalCode = 0
    /// The `SKLabelVerticalAlignmentMode` code: baseline 0, center 1, top 2, bottom 3.
    public var verticalCode = 0
    /// The most lines the text may take; 0 has no limit.
    public var numberOfLines = 1
    /// The width lines wrap at; 0 does not wrap.
    public var preferredMaxLayoutWidth: Double = 0
    /// The `SKBlendMode` code.
    public var blendCode = 0
    /// The text color.
    public var fontColor: Color = .white
    /// The color the text is mixed toward, if any.
    public var color: Color?
    /// How far the text is mixed toward `color`, kept in `0...1`.
    public var colorBlendFactor: Double = 0 {
        didSet { colorBlendFactor = min(max(colorBlendFactor, 0), 1) }
    }

    /// The default settings of a new label.
    public init() {}

    /// The engine's horizontal alignment; an unknown code centers.
    public var horizontalAlignment: Label.HorizontalAlignment {
        switch horizontalCode {
        case 1: .left
        case 2: .right
        default: .center
        }
    }

    /// The engine's vertical alignment; an unknown code aligns on the baseline.
    public var verticalAlignment: Label.VerticalAlignment {
        switch verticalCode {
        case 1: .center
        case 2: .top
        case 3: .bottom
        default: .baseline
        }
    }

    /// The color text is drawn in: the font color, mixed toward the label's color by the blend factor.
    public var tint: Color {
        guard colorBlendFactor > 0, let color else { return fontColor }
        return fontColor.mix(with: color, fraction: Float(colorBlendFactor))
    }

    /// Whether an attributed text whose paragraph style has the given `NSLineBreakMode` code is
    /// laid out one line per paragraph: only for labels of more than one line with a width.
    public func keepsParagraphsOnOneLine(lineBreakCode: Int) -> Bool {
        numberOfLines != 1 && preferredMaxLayoutWidth > 0 && TextTruncation.Style.keepsOneLine(lineBreakCode: lineBreakCode)
    }

    /// Gives the engine's label these settings, other than its text and fonts.
    @MainActor public func apply(to label: Label) {
        label.alignsToGlyphBounds = true
        label.numberOfLines = numberOfLines
        label.preferredMaxLayoutWidth = Float(preferredMaxLayoutWidth)
        label.blendMode = BlendModeCode.engine(blendCode)
        label.horizontalAlignmentMode = horizontalAlignment
        label.verticalAlignmentMode = verticalAlignment
    }
}

/// The engine's blend mode for an `SKBlendMode` code.
public enum BlendModeCode {
    /// The engine's blend mode. Subtract and the doubled multiply have no engine counterpart
    /// and draw as alpha, as does any code the SDK does not declare.
    public static func engine(_ code: Int) -> BlendMode {
        switch code {
        case 1: .add
        case 3: .multiply
        case 5: .screen
        case 6: .replace
        default: .alpha
        }
    }
}
