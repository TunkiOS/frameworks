import UIKitPrivate
import Foundation
import CoreGraphics
import ObjectiveC

// The baselines of the views with text, for the constraints and the stack views that line views up by them
// (UIViewConstraintLayout.swift). A view's baselines are those of the view it names for them; one without text there
// has its first baseline at its top and its last at its bottom.

/// How far the first baseline of a view is below the top of its bounds, and the last above their bottom.
struct ViewBaselines: Equatable {
    var first, last: CGFloat

    /// The one line of a view whose text is at a place in its height.
    init(line: CGFloat, height: CGFloat) { (first, last) = (line, height - line) }
    init(first: CGFloat, last: CGFloat) { (self.first, self.last) = (first, last) }
}

extension UIView {
    /// The view's own baselines at a size, or nil for a view that shows no text.
    /// QUIRK: a label's first baseline keeps its distance from the top and its last from the bottom, whatever the
    /// label's height, as do those of a text view that does not scroll; one that scrolls has none. A field's, a
    /// button's and a segment's follow the line they center, a field's and a segment's taken up to a whole point.
    /// Observed with constraints to the anchors of these views at three heights, for fields and labels in 18 fonts, on Mac Catalyst 27.0,
    /// pinned by runBaselineTests.
    @nonobjc func textBaselines(in size: CGSize) -> ViewBaselines? {
        switch self {
        case let label as UILabel: return label.lineBaselines(width: size.width)
        case let field as UITextField: return field.lineBaselines(in: size)
        case let text as UITextView: return text.isScrollEnabled ? nil : text.lineBaselines(width: size.width)
        case let button as UIButton: return button.contentBaselines(in: size)
        case let image as UIImageView: return image.imageBaselines(in: size)
        case is UISegmentedControl:
            let font = SegmentRecord.font, middle = (size.height - alignmentRectInsets.bottom) / 2
            return ViewBaselines(line: (middle - font.lineHeight / 2 + CGFloat(font.drawnLine.ascent)).rounded(.up), height: size.height)
        default: return nil
        }
    }

    /// The view under this one, or this one itself, whose baseline a constraint to this one's uses.
    @nonobjc func baselineSource(first: Bool) -> UIView {
        var view = self
        // A program's views may name each other; the number of steps ends that.
        for _ in 0..<16 {
            let next: UIView
            if let stack = view as? UIStackView, stack.namesOwnBaseline(first, as: UIStackView.self) {
                next = stack.baselineView(first: first) { $0.frame.height > 0 ? $0.frame.height : $0.layoutContentSize.height }
            } else if view.namesOwnBaseline(first, as: UIButton.self) {
                // The views in a button follow its size after the layout, so the button answers for them.
                return view
            } else {
                next = first ? view.forFirstBaselineLayout : view.forLastBaselineLayout
            }
            if next === view || !next.isDescendant(of: view) { return view }
            view = next
        }
        return view
    }

    /// Whether the view is of a class and names its view for baselines as that class does, no subclass having its own way.
    @nonobjc private func namesOwnBaseline(_ first: Bool, as known: UIView.Type) -> Bool {
        let selector = first ? #selector(getter: UIView.forFirstBaselineLayout) : #selector(getter: UIView.forLastBaselineLayout)
        return isKind(of: known) && method(for: selector) == known.instanceMethod(for: selector)
    }
}

// MARK: The system's space between baselines

extension UIFont {
    /// The measures the space between baselines goes by.
    @nonobjc fileprivate var spacing: BaselineSpacing.Font {
        BaselineSpacing.Font(lineHeight: Double(lineHeight), leading: Double(leading), descent: Double(-descender), capHeight: Double(capHeight))
    }
}

extension UIView {
    /// The font of the one text a view shows, for the space between baselines; nil for a view that has none.
    @nonobjc private var spacedFont: UIFont? {
        switch self {
        case let label as UILabel: return label.font
        case let field as UITextField: return field.font ?? UIFont.systemFont(ofSize: 17)
        case let text as UITextView: return text.font ?? UIFont.systemFont(ofSize: 17)
        case let button as UIButton: return button.buttonRecord.configuration == nil ? button.buttonRecord.titleFont : nil
        case is UISegmentedControl: return SegmentRecord.font
        default: return nil
        }
    }

    /// The system's space from one view's last baseline to another's first.
    ///
    /// QUIRK: the view below counts with the view it names for its first baseline, and the one above only for itself:
    /// a stack or a container of labels has no font there, and above a label, a field or a text view neither has a
    /// button, a segmented control or a text view that scrolls. A button with a configuration has no font anywhere; the
    /// space is then measured to its top, and from its bottom if the other is such a button too. Observed through the
    /// constants of constraints between these views on Mac Catalyst 27.0, pinned by runBaselineSpacingTests.
    @nonobjc static func baselineDistance(from above: UIView?, to below: UIView?) -> Double {
        let lower = below?.baselineSource(first: true)
        var upperFont = above?.spacedFont
        if lower is UILabel || lower is UITextField || lower is UITextView {
            let scrolls = (above as? UITextView)?.isScrollEnabled == true
            if above is UIButton || above is UISegmentedControl || scrolls { upperFont = nil }
        }
        func configuredBaselines(_ view: UIView?) -> ViewBaselines? {
            guard let button = view as? UIButton, button.buttonRecord.configuration != nil else { return nil }
            return button.contentBaselines(in: button.intrinsicContentSize)
        }
        var distance = BaselineSpacing.distance(above: upperFont?.spacing, below: lower?.spacedFont?.spacing)
        if let lines = configuredBaselines(lower) {
            distance += Double(lines.first) + Double(configuredBaselines(above)?.last ?? 0)
        }
        return distance
    }
}

extension UIStackView {
    /// The arranged view whose baseline is the stack's, going by heights the caller gives.
    /// QUIRK: down the stack it is the first view that shows, or the last. Across it, it is the first for first baselines
    /// of views that fill the stack or keep to its top or first baselines, the last for last baselines of views that fill
    /// it or keep to its bottom or last baselines, and the tallest otherwise: the first of several, or the stack while
    /// none has a height. Observed with labels of several sizes in every alignment on Mac Catalyst 27.0, pinned by
    /// runBaselineTests.
    @nonobjc func baselineView(first: Bool, height: (UIView) -> CGFloat) -> UIView {
        let shown = arrangedSubviews.filter { !$0.isHidden }
        guard let top = shown.first, let bottom = shown.last else { return self }
        if axis == .vertical { return first ? top : bottom }
        switch alignment {
        case .fill: return first ? top : bottom
        case .top, .firstBaseline: if first { return top }
        case .bottom, .lastBaseline: if !first { return bottom }
        default: break
        }
        var tallest: UIView = self, most: CGFloat = 0
        for view in shown where height(view) > most { (tallest, most) = (view, height(view)) }
        return tallest
    }
}

extension UITextField {
    /// The baseline of the line the field centers, as it is drawn (`drawLine`).
    /// QUIRK: an empty field, with a placeholder or without, has a line of its font's height in which the baseline is 16
    /// points down, which is where it is in the 17-point system font, whatever the font. Observed with seven fonts, two
    /// borders and two heights on Mac Catalyst 27.0, pinned by runBaselineTests.
    @nonobjc final func lineBaselines(in size: CGSize) -> ViewBaselines {
        let content = field.content
        let font = content.length > 0 ? content.attribute(.font, at: 0, effectiveRange: nil) as? UIFont ?? field.font : field.font
        let ascent = content.length > 0 ? CGFloat(tallestLine(of: content).ascent) : UIFont.systemFont(ofSize: 17).ascender.rounded()
        let middle = textRect(forBounds: CGRect(origin: .zero, size: size)).midY
        return ViewBaselines(line: (middle - font.lineHeight / 2 + ascent).rounded(.up), height: size.height)
    }
}

extension UITextView {
    /// The baselines of the first and the last line in the insets, wrapped at a width.
    @nonobjc final func lineBaselines(width: CGFloat) -> ViewBaselines {
        let inset = textContainerInset
        let laidOut = laidOut(width: width), manager = laidOut.manager
        guard laidOut.storage.length > 0, manager.numberOfGlyphs > 0 else {
            let line = (typingAttributes[.font] as? UIFont ?? textView.font ?? UIFont.systemFont(ofSize: 12)).drawnLine
            return ViewBaselines(first: inset.top + CGFloat(line.ascent), last: inset.bottom + CGFloat(line.descent))
        }
        func baseline(_ glyph: Int) -> CGFloat {
            manager.lineFragmentRect(forGlyphAt: UInt(glyph), effectiveRange: nil).minY + manager.location(forGlyphAt: UInt(glyph)).y
        }
        let used = manager.usedRect(for: laidOut.container)
        return ViewBaselines(first: inset.top + baseline(0), last: inset.bottom + used.maxY - baseline(Int(manager.numberOfGlyphs) - 1))
    }
}

extension UIButton {
    /// The baseline of the title, or of the image in a button without one.
    /// QUIRK: for a title at the top or the bottom the room a button keeps above and below it does not count, and one that
    /// fills the height has its first baseline as if it were at the top and its last as if at the bottom; observed with
    /// constraints to buttons 80 points high on Mac Catalyst 27.0, pinned by runBaselineTests.
    @nonobjc final func contentBaselines(in size: CGSize) -> ViewBaselines? {
        let content = contentRect(forBounds: CGRect(origin: .zero, size: size))
        if let text = buttonRecord.text(of: self), text.length > 0 {
            let title = buttonRecord.stackedRects(in: titleRect(forContentRect: content), of: self).title
            guard let lines = laidOutBaselines(of: text, width: nil, lines: 1) else { return nil }
            let room = buttonRecord.isPadded(self) ? ButtonRecord.titlePadding : 0
            let top = title.minY - room + lines.first, bottom = size.height - title.maxY - room + lines.last
            guard buttonRecord.configuration == nil else { return ViewBaselines(line: title.minY + lines.first, height: size.height) }
            switch contentVerticalAlignment {
            case .top: return ViewBaselines(line: top, height: size.height)
            case .bottom: return ViewBaselines(line: size.height - bottom, height: size.height)
            case .fill: return ViewBaselines(first: top, last: bottom)
            default: return ViewBaselines(line: title.minY + lines.first, height: size.height)
            }
        }
        guard let baseline = buttonRecord.shownImage(of: self)?.record.baseline else { return nil }
        return ViewBaselines(line: imageRect(forContentRect: content).maxY - baseline, height: size.height)
    }
}

extension UIImageView {
    /// The baseline of an image that has one, where the content mode puts it.
    @nonobjc final func imageBaselines(in size: CGSize) -> ViewBaselines? {
        guard let image = imageRecord.image, let baseline = image.record.baseline, image.size.height > 0 else { return nil }
        let place = UIKitPrivate.ContentMode.rect(mode: contentMode.rawValue, content: image.size, in: CGRect(origin: .zero, size: size))
        return ViewBaselines(line: place.maxY - baseline * place.height / image.size.height, height: size.height)
    }
}
