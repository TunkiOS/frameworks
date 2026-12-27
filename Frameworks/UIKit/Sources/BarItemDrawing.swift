import Foundation
import CoreGraphics
import UIKitPrivate

// What bars draw of their items: images in the tint, titles and badges. The system draws them on glass, outside the
// layer tree, so where the parts go inside an item's frame is ours (BarItemPlacement); which part shows, with which of the
// item's and the bar's looks, is documented.

extension UIBarItem {
    /// Lets the bar that shows the item draw it as it is now.
    @nonobjc final func itemChanged() {
        holder?.setNeedsLayout()
        holder?.setNeedsDisplay()
    }
}

extension UIImage {
    /// Draws the image as bars do: in a color, unless it is one to draw as it is.
    @nonobjc func drawInBar(_ frame: CGRect, color: UIColor) {
        let shown = renderingMode == .alwaysOriginal ? self : withTintColor(color, renderingMode: .alwaysOriginal)
        shown.draw(in: frame)
    }
}

/// A badge a bar draws over an item.
struct BarBadge {
    /// The text, nil for a dot.
    var text: String?
    var background: UIColor
    var attributes: [NSAttributedString.Key: Any]

    /// Draws the badge over the corner of what it is on, moved by an offset, and its text by another.
    @MainActor func draw(on content: CGRect, rightToLeft: Bool, offset: UIOffset = UIOffset(), textOffset: UIOffset = UIOffset()) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let size = text.map { ($0 as NSString).size(withAttributes: attributes) }
        let frame = BarItemPlacement.badge(on: content, text: size, rightToLeft: rightToLeft).offsetBy(dx: offset.horizontal, dy: offset.vertical)
        context.setFillColor(background.cgColor)
        context.addPath(CGPath(roundedRect: frame, cornerWidth: frame.height / 2, cornerHeight: frame.height / 2, transform: nil))
        context.fillPath()
        guard let text, let size else { return }
        (text as NSString).draw(at: CGPoint(x: frame.midX - size.width / 2 + textOffset.horizontal, y: frame.midY - size.height / 2 + textOffset.vertical),
                                withAttributes: attributes)
    }
}

extension UITabBarItem {
    /// The badge, if the item has one, in the item's own look over that of its state.
    @nonobjc final func badge(_ look: UITabBarItemStateAppearance, state: UIControl.State) -> BarBadge? {
        guard let text = badgeValue else { return nil }
        let own = badgeAttributes[state.rawValue] ?? badgeAttributes[UIControl.State.normal.rawValue] ?? [:]
        return BarBadge(text: text, background: badgeColor ?? look.badgeBackgroundColor ?? .systemRed,
                        attributes: look.badgeTextAttributes.merging(own) { $1 })
    }

    /// Draws the item in its frame: its image over its title, in the look for its state.
    @nonobjc final func draw(in frame: CGRect, selected: Bool, look: UITabBarItemAppearance, tint: UIColor, unselected: UIColor, rightToLeft: Bool) {
        let kept: UIControl.State = !isEnabled ? .disabled : selected ? .selected : .normal
        let state = !isEnabled ? look.disabled : selected ? look.selected : look.normal
        let color = !isEnabled ? UIColor.tertiaryLabel : selected ? tint : unselected
        let own = titleAttributes[kept.rawValue] ?? titleAttributes[UIControl.State.normal.rawValue] ?? [:]
        let attributes = [.foregroundColor: color].merging(state.titleTextAttributes) { $1 }.merging(own) { $1 }
        let finished = selected ? finishedSelected : finishedUnselected
        let shown = finished ?? (selected ? selectedImage ?? image : image)
        let text = (title ?? "").isEmpty ? nil : (title! as NSString)
        let places = BarItemPlacement.tab(frame: frame, image: shown?.size, title: text?.size(withAttributes: attributes))
        let inImage = places.image.map { $0.inside(imageInsets) }
        if let shown, let inImage {
            if finished != nil { shown.draw(in: inImage) } else { shown.drawInBar(inImage, color: state.iconColor ?? color) }
        }
        if let text, let place = places.title {
            let moved = CGPoint(x: place.minX + state.titlePositionAdjustment.horizontal + titlePositionAdjustment.horizontal,
                                y: place.minY + state.titlePositionAdjustment.vertical + titlePositionAdjustment.vertical)
            text.draw(at: moved, withAttributes: attributes)
        }
        let content = inImage ?? places.title ?? CGRect(x: frame.midX, y: frame.midY, width: 0, height: 0)
        badge(state, state: kept)?.draw(on: content, rightToLeft: rightToLeft, offset: state.badgePositionAdjustment, textOffset: state.badgeTitlePositionAdjustment)
    }

    /// The images set with `setFinishedSelectedImage(_:withFinishedUnselectedImage:)`, which Swift does not see.
    @nonobjc private var finishedSelected: UIImage? { value(forKey: "finishedSelectedImage") as? UIImage }
    @nonobjc private var finishedUnselected: UIImage? { value(forKey: "finishedUnselectedImage") as? UIImage }
}

extension UIBarButtonItem {
    /// Whether the item is the prominent one, which bars draw with their done look.
    @nonobjc final var isDone: Bool { style.rawValue == 2 }

    /// What the item shows: its image, or its title without one; a system item its symbol, or its name where there is
    /// no drawing of the symbol.
    ///
    /// QUIRK: an item with both an image and a title shows the image alone; observed through the items' `frame(in:)` on Mac Catalyst 27.0, pinned by runBarItemDrawingTests.
    @nonobjc final var shownContent: (title: String, image: UIImage?) {
        guard systemItem != nil, let content = ToolbarItemContent(title: title, hasImage: image != nil, hasAction: true, hasMenu: false, systemItem: systemItem) else {
            return (title ?? "", image)
        }
        // An item the program gave a title or an image keeps showing it.
        if image != nil || title != nil { return (title ?? "", image) }
        if case let .symbol(name) = content.picture, let symbol = UIImage(systemName: name) { return ("", symbol) }
        return (content.label, nil)
    }

    /// The width of the item in a bar: its own, its view's or its content's.
    @nonobjc final func barWidth(_ look: UIBarButtonItemAppearance) -> CGFloat {
        if width > 0 { return width }
        if let customView { return customView.bounds.width }
        let content = shownContent, least = paddingRemovedValue ? BarItemPlacement.unpaddedButton : 0
        if let image = content.image { return max(paddingRemovedValue ? least : BarItemPlacement.imageButton, image.size.width) }
        return max(least, (content.title as NSString).size(withAttributes: titleAttributes(look, tint: .black)).width.rounded(.up))
    }

    /// The look for the item's state.
    @nonobjc final func stateLook(_ look: UIBarButtonItemAppearance) -> UIBarButtonItemStateAppearance { isEnabled ? look.normal : look.disabled }

    /// The attributes of the item's title: its own, over the look's, over the color.
    @nonobjc final func titleAttributes(_ look: UIBarButtonItemAppearance, tint: UIColor) -> [NSAttributedString.Key: Any] {
        let own = titleAttributes[(isEnabled ? UIControl.State.normal : .disabled).rawValue] ?? titleAttributes[UIControl.State.normal.rawValue] ?? [:]
        var attributes = [.foregroundColor: color(tint)].merging(stateLook(look).titleTextAttributes) { $1 }.merging(own) { $1 }
        // A look's color is for an item that can be used, unless it has one for this state.
        if !isEnabled, stateLook(look).titleTextAttributes[.foregroundColor] == nil, titleAttributes[UIControl.State.disabled.rawValue]?[.foregroundColor] == nil {
            attributes[.foregroundColor] = color(tint)
        }
        return attributes
    }

    /// The color of what the item shows.
    @nonobjc final func color(_ tint: UIColor) -> UIColor {
        guard isEnabled else { return .tertiaryLabel }
        return isSelected ? .white : tintColor ?? tint
    }

    /// Draws the item in its frame, the bar's row high: a background, the image or the title, and the badge.
    @nonobjc final func draw(in frame: CGRect, look: UIBarButtonItemAppearance, tint: UIColor, rightToLeft: Bool) {
        let state = stateLook(look), content = shownContent, attributes = titleAttributes(look, tint: tint)
        let kept = isEnabled ? UIControl.State.normal : .disabled
        let height = min(frame.height, BarItemPlacement.imageButton)
        let platter = CGRect(x: frame.minX, y: frame.midY - height / 2, width: frame.width, height: height)
        if let background = backgroundImage(for: kept, barMetrics: .default) ?? backgroundImage(for: .normal, barMetrics: .default) {
            background.draw(in: platter.offsetBy(dx: 0, dy: backgroundVerticalPositionAdjustment(for: .default)))
        } else if let background = state.backgroundImage {
            background.draw(in: platter.offsetBy(dx: state.backgroundImagePositionAdjustment.horizontal, dy: state.backgroundImagePositionAdjustment.vertical))
        } else if isSelected, isEnabled, let context = UIGraphicsGetCurrentContext() {
            context.setFillColor((tintColor ?? tint).cgColor)
            context.addPath(CGPath(roundedRect: platter, cornerWidth: 6, cornerHeight: 6, transform: nil))
            context.fillPath()
        }
        var drawn: CGRect
        if let image = content.image {
            let size = image.size
            drawn = CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height).inside(imageInsets)
            image.drawInBar(drawn, color: color(tint))
        } else {
            let text = content.title as NSString, size = text.size(withAttributes: attributes), own = titlePositionAdjustment(for: .default)
            drawn = CGRect(x: frame.midX - size.width / 2 + own.horizontal + state.titlePositionAdjustment.horizontal,
                           y: frame.midY - size.height / 2 + own.vertical + state.titlePositionAdjustment.vertical, width: size.width, height: size.height)
            text.draw(at: drawn.origin, withAttributes: attributes)
        }
        if #available(iOS 26.0, macCatalyst 26.0, *), let badge = __badge {
            BarBadge(text: badge.stringValue, background: badge.backgroundColor ?? .systemRed,
                     attributes: [.font: badge.font ?? .systemFont(ofSize: 13), .foregroundColor: badge.foregroundColor ?? UIColor.white])
                .draw(on: drawn, rightToLeft: rightToLeft)
        }
    }
}

extension CGRect {
    /// The rectangle without insets at its sides; never smaller than nothing.
    func inside(_ insets: UIEdgeInsets) -> CGRect {
        CGRect(x: minX + insets.left, y: minY + insets.top, width: max(0, width - insets.left - insets.right), height: max(0, height - insets.top - insets.bottom))
    }
}
