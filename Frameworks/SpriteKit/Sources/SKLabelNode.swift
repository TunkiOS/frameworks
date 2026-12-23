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
    /// The layout and color settings, as the engine's label takes them.
    @nonobjc final fileprivate var style = LabelStyle()
    @nonobjc final fileprivate var textValue: String?
    @nonobjc final fileprivate var attributedValue: NSAttributedString?
    @nonobjc final fileprivate var fontNameValue: String? = LabelFontAtlas.defaultFontName
    @nonobjc final fileprivate var fontSizeValue: CGFloat = 32
    @nonobjc final fileprivate var fontColorValue: SKColor? = SKColor.white
    @nonobjc final fileprivate var colorValue: SKColor?
    @nonobjc final fileprivate var lineBreakValue: Int = Int(truncatingIfNeeded: NSLineBreakMode.byTruncatingTail.rawValue)
    @objc(labelNodeWithText:) convenience init(text: String?) { self.init(); self.text = text }
    @objc(labelNodeWithAttributedText:) convenience init(attributedText: NSAttributedString?) { self.init(); self.attributedText = attributedText }
    @objc(initWithFontNamed:) init(fontNamed fontName: String?) {
        super.init()
        setUpLabel()
        fontNameValue = fontName
        refresh()
    }
    var verticalAlignmentMode: SKLabelVerticalAlignmentMode {
        get { SKLabelVerticalAlignmentMode(rawValue: style.verticalCode) ?? SKLabelVerticalAlignmentMode(rawValue: 0)! }
        set { style.verticalCode = newValue.rawValue; refresh() }
    }
    var horizontalAlignmentMode: SKLabelHorizontalAlignmentMode {
        get { SKLabelHorizontalAlignmentMode(rawValue: style.horizontalCode) ?? SKLabelHorizontalAlignmentMode(rawValue: 0)! }
        set { style.horizontalCode = newValue.rawValue; refresh() }
    }
    var numberOfLines: Int { get { style.numberOfLines } set { style.numberOfLines = newValue; refresh() } }
    var lineBreakMode: NSLineBreakMode {
        get { NSLineBreakMode(rawValue: .init(truncatingIfNeeded: lineBreakValue)) ?? .byTruncatingTail }
        set { lineBreakValue = Int(truncatingIfNeeded: newValue.rawValue) }
    }
    var preferredMaxLayoutWidth: CGFloat {
        get { CGFloat(style.preferredMaxLayoutWidth) }
        set { style.preferredMaxLayoutWidth = Double(newValue); refresh() }
    }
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
    var fontColor: SKColor? {
        get { fontColorValue }
        set { fontColorValue = newValue; style.fontColor = (newValue ?? SKColor.white).engine; refresh() }
    }
    var colorBlendFactor: CGFloat {
        get { CGFloat(style.colorBlendFactor) }
        set { style.colorBlendFactor = Double(newValue); refresh() }
    }
    var color: SKColor? { get { colorValue } set { colorValue = newValue; style.color = newValue?.engine; refresh() } }
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: style.blendCode) ?? SKBlendMode(rawValue: 0)! }
        set { style.blendCode = newValue.rawValue; refresh() }
    }
    @objc(init) public required override init() {
        super.init()
        setUpLabel()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKLabelNode {
    /// Replaces the engine node with a label and gives it the starting state.
    @nonobjc final fileprivate func setUpLabel() {
        let node = SpriteGraph.Label(text: "", font: nil, fontSize: 32)
        node.retainedOwner = self
        engineNode = node
        refresh()
    }

    /// Copies every property to the engine's label, and gives it a font sheet that covers its text.
    @nonobjc final fileprivate func refresh() {
        let label = self.label
        style.apply(to: label)
        if var attributed = attributedValue {
            if let code = LabelTruncation.lineBreakCode(of: attributed), style.keepsParagraphsOnOneLine(lineBreakCode: code) {
                // Each paragraph stays on one line: shortened to the width, or left whole when clipping.
                if let truncation = TextTruncation.Style(lineBreakCode: code) {
                    attributed = LabelTruncation.truncated(attributed, style: truncation, width: CGFloat(style.preferredMaxLayoutWidth))
                }
                label.preferredMaxLayoutWidth = 0
            }
            label.text = attributed.string
            label.color = .white
            label.attributedText = runs(of: attributed)
        } else {
            label.attributedText = nil
            let text = textValue ?? ""
            label.text = text
            label.font = LabelFontAtlas.font(named: fontNameValue, size: fontSizeValue, covering: text)
            label.fontSize = Float(fontSizeValue)
            label.color = style.tint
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
            var color = style.tint
            if let foreground = attributes[.foregroundColor] as? SKColor { color = foreground.engine }
            let paragraph = attributes[.paragraphStyle] as? NSParagraphStyle
            let alignment: SpriteGraph.Label.HorizontalAlignment? = switch paragraph?.alignment {
            case .center?: .center
            case .right?: .right
            default: nil
            }
            result.append(SpriteGraph.Label.TextRun(
                piece, font: LabelFontAtlas.font(named: name, size: size, covering: piece), fontSize: Float(size), color: color,
                kern: Float((attributes[.kern] as? NSNumber)?.doubleValue ?? 0), alignment: alignment,
                lineSpacing: Float(paragraph?.lineSpacing ?? 0)))
        }
        return result
    }
}

extension SKLabelNode {
    @objc(sk_installEngineNode) override func installEngineNode() { setUpLabel() }
}
