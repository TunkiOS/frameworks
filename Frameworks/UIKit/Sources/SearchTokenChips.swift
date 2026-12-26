import CoreGraphics
import CoreText
import Foundation
import UIKitPrivate

// The tokens of a search field as they are shown: each a rounded box with the
// token's icon and name in white, over the color the field has for them. The
// character that stands for a token is made as wide as its box, so that the
// text after it, the insertion point and touches find their places.

/// The room of a token on its line, as Core Text asks for it.
enum SearchTokenRoom {
    static let key = NSAttributedString.Key(kCTRunDelegateAttributeName as String)

    private final class Width {
        let points: CGFloat
        init(_ points: CGFloat) { self.points = points }
    }

    /// What makes a character take a width and no height.
    static func delegate(width: CGFloat) -> CTRunDelegate? {
        var callbacks = CTRunDelegateCallbacks(
            version: kCTRunDelegateVersion1,
            dealloc: { Unmanaged<Width>.fromOpaque($0).release() },
            getAscent: { _ in 0 }, getDescent: { _ in 0 },
            getWidth: { Unmanaged<Width>.fromOpaque($0).takeUnretainedValue().points })
        return CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(Width(width)).toOpaque())
    }
}

extension UISearchToken {
    @nonobjc fileprivate final func chip(_ font: UIFont) -> SearchTokenChip {
        SearchTokenChip(iconWidth: icon.map { Double($0.size.width) }, textWidth: text.isEmpty ? 0 : Double((text as NSString).size(withAttributes: [.font: font]).width))
    }

    /// Draws the token in its box, whose name has its line's top at the point.
    @nonobjc fileprivate final func draw(at point: CGPoint, _ font: UIFont, over color: UIColor) {
        let chip = chip(font), line = font.lineHeight, rise = CGFloat(SearchTokenChip.rise)
        let box = CGRect(x: point.x + CGFloat(SearchTokenChip.side), y: point.y - rise, width: CGFloat(chip.width), height: line + 2 * rise)
        color.setFill()
        UIBezierPath(roundedRect: box, cornerRadius: CGFloat(SearchTokenChip.cornerRadius)).fill()
        if let icon {
            let size = icon.size
            let shown = icon.renderingMode == .alwaysTemplate || icon.renderingMode == .automatic && icon.isSymbolImage ? icon.withTintColor(.white, renderingMode: .alwaysOriginal) : icon
            shown.draw(in: CGRect(x: box.minX + CGFloat(chip.iconX), y: box.midY - size.height / 2, width: size.width, height: size.height))
        }
        (text as NSString).draw(at: CGPoint(x: box.minX + CGFloat(chip.textX), y: point.y), withAttributes: [.font: font, .foregroundColor: UIColor.white])
    }
}

extension UITextField {
    /// The text with each token's character as wide as the token is shown, in the field's font.
    @nonobjc final func makingTokenRoom(in text: NSAttributedString) -> NSAttributedString {
        guard self is UISearchTextField, text.length > 0, text.attribute(.compatSearchToken, at: 0, effectiveRange: nil) != nil else { return text }
        let made = NSMutableAttributedString(attributedString: text)
        for index in 0..<text.length {
            guard let token = text.attribute(.compatSearchToken, at: index, effectiveRange: nil) as? UISearchToken else { continue }
            let isBeforeText = index + 1 < text.length && text.attribute(.compatSearchToken, at: index + 1, effectiveRange: nil) == nil
            guard let delegate = SearchTokenRoom.delegate(width: CGFloat(token.chip(field.font).advance(beforeText: isBeforeText))) else { continue }
            made.addAttributes([.font: field.font, SearchTokenRoom.key: delegate], range: NSRange(location: index, length: 1))
        }
        return made
    }

    /// Draws the tokens of a line of the field that starts at a point.
    @nonobjc final func drawTokens(of text: NSAttributedString, at point: CGPoint) {
        guard let color = (self as? UISearchTextField)?.tokenBackgroundColor, text.length > 0 else { return }
        var line: SingleLineText?
        for index in 0..<text.length {
            guard let token = text.attribute(.compatSearchToken, at: index, effectiveRange: nil) as? UISearchToken else { continue }
            let measured = line ?? SingleLineText(text)
            line = measured
            token.draw(at: CGPoint(x: point.x + min(measured.x(at: index), measured.x(at: index + 1)), y: point.y), field.font, over: color)
        }
    }
}
