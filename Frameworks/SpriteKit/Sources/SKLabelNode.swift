import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
import CoreText
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif


@objc @implementation
extension SKLabelNode {
    @nonobjc final fileprivate var label: SpriteGraph.Label { engineNode as! SpriteGraph.Label }
    @nonobjc final fileprivate var textValue: String?
    @nonobjc final fileprivate var attributedValue: NSAttributedString?
    @nonobjc final fileprivate var fontNameValue: String? = LabelFontAtlas.defaultFontName
    @nonobjc final fileprivate var fontSizeValue: CGFloat = 32
    @nonobjc final fileprivate var fontColorValue: SKColor? = SKColor.white
    @nonobjc final fileprivate var colorValue: SKColor?
    @nonobjc final fileprivate var blendFactorValue: CGFloat = 0
    @nonobjc final fileprivate var blendModeValue: Int = 0
    @nonobjc final fileprivate var verticalValue: Int = 0
    @nonobjc final fileprivate var horizontalValue: Int = 0
    @nonobjc final fileprivate var linesValue: Int = 1
    @nonobjc final fileprivate var lineBreakValue: Int = Int(truncatingIfNeeded: NSLineBreakMode.byTruncatingTail.rawValue)
    @nonobjc final fileprivate var layoutWidthValue: CGFloat = 0
    @objc(labelNodeWithText:) convenience init(text: String?) { self.init(); self.text = text }
    @objc(labelNodeWithAttributedText:) convenience init(attributedText: NSAttributedString?) { self.init(); self.attributedText = attributedText }
    @objc(initWithFontNamed:) init(fontNamed fontName: String?) {
        super.init()
        setUpLabel()
        fontNameValue = fontName
        refresh()
    }
    var verticalAlignmentMode: SKLabelVerticalAlignmentMode {
        get { SKLabelVerticalAlignmentMode(rawValue: verticalValue) ?? SKLabelVerticalAlignmentMode(rawValue: 0)! }
        set { verticalValue = newValue.rawValue; refresh() }
    }
    var horizontalAlignmentMode: SKLabelHorizontalAlignmentMode {
        get { SKLabelHorizontalAlignmentMode(rawValue: horizontalValue) ?? SKLabelHorizontalAlignmentMode(rawValue: 0)! }
        set { horizontalValue = newValue.rawValue; refresh() }
    }
    var numberOfLines: Int { get { linesValue } set { linesValue = newValue; refresh() } }
    var lineBreakMode: NSLineBreakMode {
        get { NSLineBreakMode(rawValue: .init(truncatingIfNeeded: lineBreakValue)) ?? .byTruncatingTail }
        set { lineBreakValue = Int(truncatingIfNeeded: newValue.rawValue) }
    }
    var preferredMaxLayoutWidth: CGFloat { get { layoutWidthValue } set { layoutWidthValue = newValue; refresh() } }
    var fontName: String? { get { fontNameValue } set { fontNameValue = newValue; refresh() } }
    var text: String? {
        get { attributedValue == nil ? textValue : nil }
        set { textValue = newValue; attributedValue = nil; refresh() }
    }
    var attributedText: NSAttributedString? {
        get { attributedValue }
        set { attributedValue = newValue; if newValue != nil { textValue = nil }; refresh() }
    }
    var fontSize: CGFloat { get { fontSizeValue } set { fontSizeValue = newValue; refresh() } }
    var fontColor: SKColor? { get { fontColorValue } set { fontColorValue = newValue; refresh() } }
    var colorBlendFactor: CGFloat { get { blendFactorValue } set { blendFactorValue = min(max(newValue, 0), 1); refresh() } }
    var color: SKColor? { get { colorValue } set { colorValue = newValue; refresh() } }
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue) ?? SKBlendMode(rawValue: 0)! }
        set { blendModeValue = newValue.rawValue; refresh() }
    }
    @objc(init) public required override init() {
        super.init()
        setUpLabel()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setUpLabel()
    }
}

extension SKLabelNode {
    /// Replaces the engine node with a label and gives it the starting state.
    @nonobjc final fileprivate func setUpLabel() {
        let node = SpriteGraph.Label(text: "", font: nil, fontSize: 32)
        node.retainedOwner = self
        engineNode = node
        refresh()
    }

    /// The color text is drawn in: the font color, mixed toward the label's color by the blend factor.
    @nonobjc final fileprivate var tint: Color {
        let base = (fontColorValue ?? SKColor.white).engine
        guard blendFactorValue > 0, let colorValue else { return base }
        return base.mix(with: colorValue.engine, fraction: Float(blendFactorValue))
    }

    /// Copies every property to the engine's label, and gives it a font sheet that covers its text.
    @nonobjc final fileprivate func refresh() {
        let label = self.label
        label.alignsToGlyphBounds = true
        label.numberOfLines = linesValue
        label.preferredMaxLayoutWidth = Float(layoutWidthValue)
        label.blendMode = engineBlendMode(blendModeValue)
        label.horizontalAlignmentMode = switch horizontalValue {
        case 1: .left
        case 2: .right
        default: .center
        }
        label.verticalAlignmentMode = switch verticalValue {
        case 1: .center
        case 2: .top
        case 3: .bottom
        default: .baseline
        }
        if var attributed = attributedValue {
            if linesValue != 1, layoutWidthValue > 0, let mode = LabelTruncation.mode(of: attributed), LabelTruncation.keepsParagraphsOnOneLine(mode) {
                // Each paragraph stays on one line: shortened to the width, or left whole when clipping.
                attributed = LabelTruncation.truncated(attributed, mode: mode, width: layoutWidthValue)
                label.preferredMaxLayoutWidth = 0
            }
            label.text = attributed.string
            label.color = .white
            label.attributedText = runs(of: attributed)
        } else {
            label.attributedText = nil
            let text = textValue ?? ""
            label.text = text
            label.font = LabelFontAtlas.shared.font(named: fontNameValue, size: fontSizeValue, covering: text)
            label.fontSize = Float(fontSizeValue)
            label.color = tint
        }
    }

    /// The attributed string as runs of one font, size and color each.
    @nonobjc final fileprivate func runs(of text: NSAttributedString) -> [SpriteGraph.Label.TextRun] {
        var result: [SpriteGraph.Label.TextRun] = []
        let whole = NSRange(location: 0, length: text.length)
        text.enumerateAttributes(in: whole, options: []) { attributes, range, _ in
            var name = fontNameValue, size = fontSizeValue
            if let font = attributes[.font] {
                let ctFont = unsafeBitCast(font as AnyObject, to: CTFont.self)
                name = CTFontCopyPostScriptName(ctFont) as String
                size = CTFontGetSize(ctFont)
            }
            let piece = (text.string as NSString).substring(with: range)
            var color = tint
            if let foreground = attributes[.foregroundColor] as? SKColor { color = foreground.engine }
            let style = attributes[.paragraphStyle] as? NSParagraphStyle
            let alignment: SpriteGraph.Label.HorizontalAlignment? = switch style?.alignment {
            case .center?: .center
            case .right?: .right
            default: nil
            }
            result.append(SpriteGraph.Label.TextRun(
                piece, font: LabelFontAtlas.shared.font(named: name, size: size, covering: piece), fontSize: Float(size), color: color,
                kern: Float((attributes[.kern] as? NSNumber)?.doubleValue ?? 0), alignment: alignment,
                lineSpacing: Float(style?.lineSpacing ?? 0)))
        }
        return result
    }
}
