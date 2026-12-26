import Foundation
import UIKit

// The bounds a view puts on the text size it takes from what holds it, and images that grow with the text. Recorded from
// the system's UIKit on Mac Catalyst 27.0.

private final class Outer: UIView {}
private final class Inner: UIView {}

@MainActor private func category(_ view: UIView) -> UIContentSizeCategory { view.traitCollection.preferredContentSizeCategory }

@MainActor func runContentSizeLimitTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let outer = Outer(frame: window.bounds), inner = Inner(frame: window.bounds)
    outer.addSubview(inner)
    window.addSubview(outer)
    window.layoutIfNeeded()
    check(outer.minimumContentSizeCategory == nil && outer.maximumContentSizeCategory == nil, "no bounds at first")
    check(category(outer) == .large, "the text size is large")

    var heard = 0
    _ = inner.registerForTraitChanges([UITraitPreferredContentSizeCategory.self]) { (_: Inner, _: UITraitCollection) in heard += 1 }
    outer.minimumContentSizeCategory = .accessibilityLarge
    check(category(outer) == .large, "a bound waits for the next update")
    window.layoutIfNeeded()
    check(category(outer) == .accessibilityLarge && category(inner) == .accessibilityLarge && heard == 1, "and reaches the subviews")
    outer.minimumContentSizeCategory = nil
    outer.maximumContentSizeCategory = .small
    window.layoutIfNeeded()
    check(category(outer) == .small && category(inner) == .small, "an upper bound")
    inner.minimumContentSizeCategory = .extraLarge
    window.layoutIfNeeded()
    check(category(outer) == .small && category(inner) == .extraLarge, "a subview's own bound counts for what it takes from there")
    inner.minimumContentSizeCategory = nil

    // The view's own override is not held by its bounds; a subview's bounds hold what they inherit of it.
    outer.traitOverrides.preferredContentSizeCategory = .accessibilityExtraLarge
    inner.maximumContentSizeCategory = .extraLarge
    outer.updateTraitsIfNeeded()
    check(category(outer) == .accessibilityExtraLarge && category(inner) == .extraLarge, "an override goes past the view's own bound")
    outer.traitOverrides.remove(UITraitPreferredContentSizeCategory.self)
    inner.maximumContentSizeCategory = nil
    check(!outer.traitOverrides.contains(UITraitPreferredContentSizeCategory.self), "a bound is no override")

    // Bounds that cross, and values that are none.
    outer.maximumContentSizeCategory = nil
    outer.minimumContentSizeCategory = .large
    outer.maximumContentSizeCategory = .small
    check(outer.minimumContentSizeCategory == .small && outer.maximumContentSizeCategory == .small, "the upper bound wins")
    outer.maximumContentSizeCategory = nil
    check(outer.minimumContentSizeCategory == .small, "and the lower one stays where it went")
    outer.minimumContentSizeCategory = .unspecified
    check(outer.minimumContentSizeCategory == nil, "unspecified is no bound")

    // The description.
    func address(_ view: UIView) -> String { "0x" + String(UInt(bitPattern: Unmanaged.passUnretained(view).toOpaque()), radix: 16) }
    let alone = Inner(frame: .zero)
    let name = "<\(NSStringFromClass(Inner.self)):\(address(alone))>"
    check(alone.appliedContentSizeCategoryLimitsDescription == " 1. \(name): L\n--> L", "a view on its own")
    alone.minimumContentSizeCategory = .accessibilityLarge
    alone.updateTraitsIfNeeded()
    check(alone.appliedContentSizeCategoryLimitsDescription == " 1. \(name): AX-L <= (none->)AX-L <= -\n--> AX-L", "with a bound")
    outer.maximumContentSizeCategory = .small
    outer.updateTraitsIfNeeded()
    let lines = outer.appliedContentSizeCategoryLimitsDescription.components(separatedBy: "\n")
    check(lines == [" 2. <UIWindow:\(address(window))>: - <= (none->)L <= S",
                    " 1. <\(NSStringFromClass(Outer.self)):\(address(outer))>: - <= (L->)S <= S", "--> S"], "from the window down: \(lines)")

    // QUIRK: a window's bounds change nothing.
    outer.maximumContentSizeCategory = nil
    window.minimumContentSizeCategory = .accessibilityMedium
    window.updateTraitsIfNeeded()
    window.layoutIfNeeded()
    check(category(window) == .large && category(outer) == .large && window.minimumContentSizeCategory == .accessibilityMedium,
          "a window keeps its bounds without effect")

    // A controller's view is held; the controller is not.
    let controller = UIViewController()
    controller.view.maximumContentSizeCategory = .small
    controller.view.updateTraitsIfNeeded()
    check(category(controller.view) == .small && controller.traitCollection.preferredContentSizeCategory == .large, "a controller's view")
}

@MainActor func runImageSizeAdjustingTests() {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 7), format: format).image { $0.fill(CGRect(x: 0, y: 0, width: 10, height: 7)) }
    let view = UIImageView(image: picture)
    check(!view.adjustsImageSizeForAccessibilityContentSizeCategory && !UIButton().adjustsImageSizeForAccessibilityContentSizeCategory
            && !NSTextAttachment().adjustsImageSizeForAccessibilityContentSizeCategory, "images are not adjusted at first")
    func size(_ category: UIContentSizeCategory) -> CGSize {
        view.traitOverrides.preferredContentSizeCategory = category
        view.updateTraitsIfNeeded()
        check(view.sizeThatFits(.zero) == view.intrinsicContentSize, "both sizes agree")
        return view.intrinsicContentSize
    }
    check(size(.accessibilityExtraExtraExtraLarge) == picture.size, "nor at the largest size")
    view.adjustsImageSizeForAccessibilityContentSizeCategory = true
    let factors: [(UIContentSizeCategory, CGFloat)] = [
        (.small, 1), (.extraExtraExtraLarge, 1), (.accessibilityMedium, 1.5), (.accessibilityLarge, 2), (.accessibilityExtraLarge, 2),
        (.accessibilityExtraExtraLarge, 2.5), (.accessibilityExtraExtraExtraLarge, 3),
    ]
    for (category, factor) in factors {
        check(size(category) == CGSize(width: 10 * factor, height: 7 * factor), "an adjusted image at \(category.rawValue)")
    }
    check(view.frame.size == picture.size, "the frame is left alone")
    if let symbol = UIImage(systemName: "star") {
        view.image = symbol
        check(size(.accessibilityExtraExtraExtraLarge) == symbol.size, "a symbol image is not adjusted")
    }

    // Constraints follow the change.
    let holder = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200)), window = UIWindow(frame: holder.frame)
    let placed = UIImageView(image: picture)
    placed.adjustsImageSizeForAccessibilityContentSizeCategory = true
    placed.translatesAutoresizingMaskIntoConstraints = false
    holder.addSubview(placed)
    window.addSubview(holder)
    NSLayoutConstraint.activate([placed.leadingAnchor.constraint(equalTo: holder.leadingAnchor), placed.topAnchor.constraint(equalTo: holder.topAnchor)])
    window.layoutIfNeeded()
    check(placed.frame.size == picture.size, "placed at its own size")
    holder.traitOverrides.preferredContentSizeCategory = .accessibilityLarge
    window.layoutIfNeeded()
    holder.layoutIfNeeded()
    check(placed.frame.size == CGSize(width: 20, height: 14), "and larger with the text: \(placed.frame.size)")

    // A button's image, unless a configuration shows it.
    let button = UIButton(frame: CGRect(x: 0, y: 0, width: 100, height: 60))
    button.setImage(picture, for: .normal)
    button.adjustsImageSizeForAccessibilityContentSizeCategory = true
    button.traitOverrides.preferredContentSizeCategory = .accessibilityLarge
    button.updateTraitsIfNeeded()
    button.layoutIfNeeded()
    check(button.imageView?.frame.size == CGSize(width: 20, height: 14), "a button's image grows")
    var configuration = UIButton.Configuration.plain()
    configuration.image = picture
    let configured = UIButton(configuration: configuration)
    let before = configured.intrinsicContentSize
    configured.adjustsImageSizeForAccessibilityContentSizeCategory = true
    configured.traitOverrides.preferredContentSizeCategory = .accessibilityLarge
    configured.updateTraitsIfNeeded()
    check(configured.intrinsicContentSize == before, "a configuration's does not")

    // Archives keep the flag of a view and a button.
    for object in [view, button] as [UIView] {
        guard let data = try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false),
              let reader = try? NSKeyedUnarchiver(forReadingFrom: data) else { check(false, "an archive"); continue }
        reader.requiresSecureCoding = false
        let read = reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? any UIAccessibilityContentSizeCategoryImageAdjusting
        check(read?.adjustsImageSizeForAccessibilityContentSizeCategory == true, "\(type(of: object)) is archived with the flag")
    }

    // QUIRK: an attachment only keeps it.
    let attachment = NSTextAttachment()
    attachment.image = picture
    attachment.adjustsImageSizeForAccessibilityContentSizeCategory = true
    let label = UILabel()
    label.attributedText = NSAttributedString(attachment: attachment)
    let plain = label.intrinsicContentSize
    label.traitOverrides.preferredContentSizeCategory = .accessibilityExtraExtraExtraLarge
    label.updateTraitsIfNeeded()
    check(attachment.adjustsImageSizeForAccessibilityContentSizeCategory && label.intrinsicContentSize == plain, "an attachment keeps its size")
}
