import Foundation
import CoreGraphics
import UIKitPrivate

// The bar appearance objects. Defaults are those observed on Mac Catalyst
// 27.0 (BarAppearanceTests), except where this repository has no value to
// give yet: colors that follow the interface style are left out of the
// default text attributes. The default background's blur is kept and not drawn.

/// The values of the bar appearance subclasses, kept by every appearance so
/// that copying needs no help from the subclasses.
final class BarAppearanceExtras {
    var titleAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 17, weight: .semibold)]
    var titleOffset = UIOffset()
    var subtitleAttributes: [NSAttributedString.Key: Any] = [:]
    var largeTitleAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 34, weight: .bold)]
    var largeSubtitleAttributes: [NSAttributedString.Key: Any] = [:]
    var button = UIBarButtonItemAppearance(style: .plain)
    var prominent = UIBarButtonItemAppearance(style: UIBarButtonItem.Style(rawValue: 2)!)
    var back = UIBarButtonItemAppearance(style: .plain)
    var backIndicator: UIImage?
    var backIndicatorMask: UIImage?
    var stacked = UITabBarItemAppearance(style: .stacked)
    var inline = UITabBarItemAppearance(style: .inline)
    var compactInline = UITabBarItemAppearance(style: .compactInline)
    var selectionTint: UIColor?
    var selectionImage: UIImage?
    var positioning = UITabBar.ItemPositioning.automatic
    var itemWidth: CGFloat = 0
    var itemSpacing: CGFloat = 0

    init() {}

    init(copying other: BarAppearanceExtras) {
        titleAttributes = other.titleAttributes
        titleOffset = other.titleOffset
        subtitleAttributes = other.subtitleAttributes
        largeTitleAttributes = other.largeTitleAttributes
        largeSubtitleAttributes = other.largeSubtitleAttributes
        button = other.button.copied()
        prominent = other.prominent.copied()
        back = other.back.copied()
        backIndicator = other.backIndicator
        backIndicatorMask = other.backIndicatorMask
        stacked = other.stacked.copied()
        inline = other.inline.copied()
        compactInline = other.compactInline.copied()
        selectionTint = other.selectionTint
        selectionImage = other.selectionImage
        positioning = other.positioning
        itemWidth = other.itemWidth
        itemSpacing = other.itemSpacing
    }

    /// The image standing for the system's back chevron, which this repository does not draw.
    static let systemBackIndicator = UIImage()
}

@objc @implementation
extension UIBarAppearance {
    @nonobjc final var extras = BarAppearanceExtras()
    /// The background last chosen by a `configureWith…` method, as an archive has it (`BarItemArchive.backgroundVisibility`).
    @nonobjc final var backgroundVisibility = 0
    /// The background last chosen by a `configureWith…` method, nil once a value of it was changed.
    @nonobjc final var untouchedBackground: BarBackground?

    /// An appearance for the pad idiom, the one observed for a fresh appearance on Mac Catalyst 27.0.
    @objc convenience override init() { self.init(idiom: .pad) }

    /// An appearance for the idiom, with the default background.
    @objc(initWithIdiom:) init(idiom: UIUserInterfaceIdiom) {
        self.idiom = idiom
        super.init()
        applyStart()
    }

    /// An appearance with the other's values and idiom.
    @objc(initWithBarAppearance:) init(barAppearance: UIBarAppearance) {
        idiom = barAppearance.idiom
        backgroundEffect = barAppearance.backgroundEffect
        backgroundColor = barAppearance.backgroundColor
        backgroundImage = barAppearance.backgroundImage
        backgroundImageContentMode = barAppearance.backgroundImageContentMode
        shadowColor = barAppearance.shadowColor
        shadowImage = barAppearance.shadowImage
        overrideUserInterfaceStyle = barAppearance.overrideUserInterfaceStyle
        extras = BarAppearanceExtras(copying: barAppearance.extras)
        backgroundVisibility = barAppearance.backgroundVisibility
        untouchedBackground = barAppearance.untouchedBackground
        super.init()
    }

    /// An appearance read from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        idiom = coder.containsValue(forKey: BarItemArchive.idiom) ? UIUserInterfaceIdiom(rawValue: coder.decodeInteger(forKey: BarItemArchive.idiom)) ?? .unspecified : .pad
        super.init()
        readAppearanceArchive(coder)
    }

    /// The idiom it was made for.
    @objc let idiom: UIUserInterfaceIdiom

    /// The same copy.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { copied() }

    /// A blur of the system's chrome with a hairline shadow, and no color or image.
    ///
    /// QUIRK: a navigation bar's appearance gets the transparent background; observed on Mac Catalyst 27.0, pinned by
    /// runBarAppearanceDefaultTests.
    @objc func configureWithDefaultBackground() { applyStart() }
    /// The system's background color, with a hairline shadow.
    @objc func configureWithOpaqueBackground() { apply(.opaque) }
    /// No background and no shadow.
    @objc func configureWithTransparentBackground() { apply(.transparent) }

    /// The blur behind the bar.
    @objc var backgroundEffect: UIBlurEffect? { didSet { touched(oldValue, backgroundEffect) } }
    /// The color over the blur.
    @objc var backgroundColor: UIColor? { didSet { touched(oldValue, backgroundColor) } }
    /// An image over the color.
    @objc var backgroundImage: UIImage? { didSet { touched(oldValue, backgroundImage) } }
    /// How the image fills the bar.
    @objc var backgroundImageContentMode = UIView.ContentMode.scaleToFill {
        didSet { if oldValue != backgroundImageContentMode { untouchedBackground = nil } }
    }
    /// The shadow's color.
    @objc var shadowColor: UIColor? { didSet { touched(oldValue, shadowColor) } }
    /// The shadow's image.
    @objc var shadowImage: UIImage? { didSet { touched(oldValue, shadowImage) } }
    /// The interface style of the bar's contents.
    @objc var overrideUserInterfaceStyle = UIUserInterfaceStyle.unspecified
}

extension UIBarAppearance {
    /// A copy as an appearance of the same system class.
    @nonobjc final func copied<Appearance: UIBarAppearance>() -> Appearance {
        let made: UIBarAppearance
        switch self {
        case is UINavigationBarAppearance: made = UINavigationBarAppearance(barAppearance: self)
        case is UIToolbarAppearance: made = UIToolbarAppearance(barAppearance: self)
        case is UITabBarAppearance: made = UITabBarAppearance(barAppearance: self)
        default: made = UIBarAppearance(barAppearance: self)
        }
        return made as! Appearance
    }

    /// The color of the hairline between a bar and the content.
    ///
    /// QUIRK: black at 0.3, and white at 0.15 in a dark interface; observed on Mac Catalyst 27.0, pinned by
    /// runBarAppearanceDefaultTests.
    @nonobjc static let chromeShadow = UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 1, alpha: 0.15) : UIColor(white: 0, alpha: 0.3)
    }

    /// Notes that a value of the background was changed, by setting one not equal to the one before.
    @nonobjc final func touched(_ old: NSObject?, _ new: NSObject?) {
        if let old, let new, old.isEqual(new) { return }
        if old != nil || new != nil { untouchedBackground = nil }
    }

    /// Gives the appearance the background its class starts with.
    @nonobjc final func applyStart() { apply(self is UINavigationBarAppearance ? .transparent : .default) }

    @nonobjc final func apply(_ background: BarBackground) {
        let plan = background.plan
        backgroundEffect = plan.blurEffect ? UIBlurEffect(style: .systemChromeMaterial) : nil
        backgroundColor = plan.systemBackgroundColor ? .systemBackground : nil
        if plan.clearsBackgroundImage { backgroundImage = nil }
        backgroundImageContentMode = .scaleToFill
        shadowColor = plan.chromeShadowColor ? UIBarAppearance.chromeShadow : nil
        if plan.clearsShadowImage { shadowImage = nil }
        backgroundVisibility = BarItemArchive.visibility(of: background)
        untouchedBackground = background
    }
}

@objc @implementation
extension UIBarButtonItemStateAppearance {
    /// Raises: a state's look belongs to an item appearance, which makes it.
    /// QUIRK: NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        super.init()
        if !(self is any MadeByOwner) {
            raiseForInit("UIBarButtonItemStateAppearance", .invalidArgumentException, use: "the states of a UIBarButtonItemAppearance")
        }
    }

    /// The title's text attributes.
    @objc var titleTextAttributes: [NSAttributedString.Key: Any] = [:]
    /// How far the title moves.
    @objc var titlePositionAdjustment = UIOffset()
    /// The background image.
    @objc var backgroundImage: UIImage?
    /// How far the background moves.
    @objc var backgroundImagePositionAdjustment = UIOffset()
}

@objc @implementation
extension UIBarButtonItemAppearance {
    /// The look of plain items.
    @objc convenience override init() { self.init(style: .plain) }

    /// The system's look for items of the style: medium text for plain items, semibold for prominent.
    @objc(initWithStyle:) init(style: UIBarButtonItem.Style) {
        super.init()
        configureWithDefault(for: style)
    }

    /// Reads the style and the values changed from it.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }

    /// A copy with copies of the state looks.
    @nonobjc final func copied() -> UIBarButtonItemAppearance {
        let other = UIBarButtonItemAppearance(style: .plain)
        other.itemStyle = itemStyle
        for (mine, theirs) in [(normal, other.normal), (highlighted, other.highlighted), (disabled, other.disabled), (focused, other.focused)] {
            theirs.titleTextAttributes = mine.titleTextAttributes
            theirs.titlePositionAdjustment = mine.titlePositionAdjustment
            theirs.backgroundImage = mine.backgroundImage
            theirs.backgroundImagePositionAdjustment = mine.backgroundImagePositionAdjustment
        }
        return other
    }

    /// A copy with copies of the state looks.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { copied() }

    /// Puts back the system's look for the style in every state.
    @objc(configureWithDefaultForStyle:) func configureWithDefault(for style: UIBarButtonItem.Style) {
        itemStyle = style.rawValue
        let weight: UIFont.Weight = style.rawValue <= 1 ? .medium : .semibold
        for state in [normal, highlighted, disabled, focused] {
            state.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 17, weight: weight)]
            state.titlePositionAdjustment = UIOffset()
            state.backgroundImage = nil
            state.backgroundImagePositionAdjustment = UIOffset()
        }
    }

    /// The style last configured, which an archive records.
    @nonobjc final var itemStyle = 0

    /// The look when enabled.
    @objc let normal = OwnedBarButtonItemState.make()
    /// The look while pressed.
    @objc let highlighted = OwnedBarButtonItemState.make()
    /// The look when disabled.
    @objc let disabled = OwnedBarButtonItemState.make()
    /// The look with focus.
    @objc let focused = OwnedBarButtonItemState.make()
}

@objc @implementation
extension UINavigationBarAppearance {
    /// The title's text attributes; a semibold 17-point font at first.
    @objc var titleTextAttributes: [NSAttributedString.Key: Any] {
        get { extras.titleAttributes }
        set { extras.titleAttributes = newValue }
    }
    /// How far the title moves.
    @objc var titlePositionAdjustment: UIOffset {
        get { extras.titleOffset }
        set { extras.titleOffset = newValue }
    }
    /// The subtitle's text attributes.
    @objc var subtitleTextAttributes: [NSAttributedString.Key: Any] {
        get { extras.subtitleAttributes }
        set { extras.subtitleAttributes = newValue }
    }
    /// The large title's text attributes; a bold 34-point font at first.
    @objc var largeTitleTextAttributes: [NSAttributedString.Key: Any] {
        get { extras.largeTitleAttributes }
        set { extras.largeTitleAttributes = newValue }
    }
    /// The large subtitle's text attributes.
    @objc var largeSubtitleTextAttributes: [NSAttributedString.Key: Any] {
        get { extras.largeSubtitleAttributes }
        set { extras.largeSubtitleAttributes = newValue }
    }
    /// The look of plain items: the object kept, which may be changed in place; setting keeps a copy.
    @objc var buttonAppearance: UIBarButtonItemAppearance {
        get { extras.button }
        set { extras.button = newValue.copied() }
    }
    /// The look of prominent items.
    @objc var prominentButtonAppearance: UIBarButtonItemAppearance {
        get { extras.prominent }
        set { extras.prominent = newValue.copied() }
    }
    /// The look of the back button.
    @objc var backButtonAppearance: UIBarButtonItemAppearance {
        get { extras.back }
        set { extras.back = newValue.copied() }
    }
    /// The back chevron; an image standing for the system's at first.
    @objc var backIndicatorImage: UIImage { extras.backIndicator ?? BarAppearanceExtras.systemBackIndicator }
    /// The chevron's mask.
    @objc var backIndicatorTransitionMaskImage: UIImage { extras.backIndicatorMask ?? BarAppearanceExtras.systemBackIndicator }

    /// Sets both images; if either is nil both go back to the system's.
    @objc(setBackIndicatorImage:transitionMaskImage:) func setBackIndicatorImage(_ backIndicatorImage: UIImage?, transitionMaskImage backIndicatorTransitionMaskImage: UIImage?) {
        if let backIndicatorImage, let backIndicatorTransitionMaskImage {
            extras.backIndicator = backIndicatorImage
            extras.backIndicatorMask = backIndicatorTransitionMaskImage
        } else {
            extras.backIndicator = nil
            extras.backIndicatorMask = nil
        }
    }

    /// The same object as the prominent button appearance.
    @objc var doneButtonAppearance: UIBarButtonItemAppearance {
        get { extras.prominent }
        set { extras.prominent = newValue.copied() }
    }
}

@objc @implementation
extension UIToolbarAppearance {
    /// The look of plain items; setting keeps a copy.
    @objc var buttonAppearance: UIBarButtonItemAppearance {
        get { extras.button }
        set { extras.button = newValue.copied() }
    }
    /// The look of prominent items.
    @objc var prominentButtonAppearance: UIBarButtonItemAppearance {
        get { extras.prominent }
        set { extras.prominent = newValue.copied() }
    }
    /// The same object as the prominent button appearance.
    @objc var doneButtonAppearance: UIBarButtonItemAppearance {
        get { extras.prominent }
        set { extras.prominent = newValue.copied() }
    }
}

@objc @implementation
extension UITabBarItemStateAppearance {
    /// Raises: a state's look belongs to an item appearance, which makes it.
    /// QUIRK: NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by runMadeRaiseTests.
    @objc override init() {
        super.init()
        if !(self is any MadeByOwner) {
            raiseForInit("UITabBarItemStateAppearance", .invalidArgumentException, use: "the states of a UITabBarItemAppearance")
        }
    }

    /// The title's text attributes.
    @objc var titleTextAttributes: [NSAttributedString.Key: Any] = [:]
    /// How far the title moves.
    @objc var titlePositionAdjustment = UIOffset()
    /// The icon's color.
    @objc var iconColor: UIColor?
    /// How far the badge moves.
    @objc var badgePositionAdjustment = UIOffset()
    /// The badge's fill.
    @objc var badgeBackgroundColor: UIColor?
    /// The badge text's attributes.
    @objc var badgeTextAttributes: [NSAttributedString.Key: Any] = [:]
    /// How far the badge's text moves.
    @objc var badgeTitlePositionAdjustment = UIOffset()
}

@objc @implementation
extension UITabBarItemAppearance {
    /// The look of stacked items.
    @objc convenience override init() { self.init(style: .stacked) }

    /// The system's look: medium 10-point titles, red badges with white 13-point text.
    @objc(initWithStyle:) init(style: UITabBarItemAppearance.Style) {
        super.init()
        configureWithDefault(for: style)
    }

    /// Reads the style and the values changed from it.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }

    /// A copy with copies of the state looks.
    @nonobjc final func copied() -> UITabBarItemAppearance {
        let other = UITabBarItemAppearance(style: .stacked)
        other.itemStyle = itemStyle
        for (mine, theirs) in [(normal, other.normal), (selected, other.selected), (disabled, other.disabled), (focused, other.focused)] {
            theirs.titleTextAttributes = mine.titleTextAttributes
            theirs.titlePositionAdjustment = mine.titlePositionAdjustment
            theirs.iconColor = mine.iconColor
            theirs.badgePositionAdjustment = mine.badgePositionAdjustment
            theirs.badgeBackgroundColor = mine.badgeBackgroundColor
            theirs.badgeTextAttributes = mine.badgeTextAttributes
            theirs.badgeTitlePositionAdjustment = mine.badgeTitlePositionAdjustment
        }
        return other
    }

    /// A copy with copies of the state looks.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { copied() }

    /// Puts back the system's look in every state.
    @objc(configureWithDefaultForStyle:) func configureWithDefault(for style: UITabBarItemAppearance.Style) {
        itemStyle = style.rawValue
        for state in [normal, selected, disabled, focused] {
            state.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 10, weight: .medium)]
            state.titlePositionAdjustment = UIOffset()
            state.iconColor = nil
            state.badgePositionAdjustment = UIOffset()
            state.badgeBackgroundColor = .systemRed
            state.badgeTextAttributes = [.font: UIFont.systemFont(ofSize: 13), .foregroundColor: UIColor.white]
            state.badgeTitlePositionAdjustment = UIOffset()
        }
    }

    /// The style last configured, which an archive records.
    @nonobjc final var itemStyle = 0

    /// The look of an unselected item.
    @objc let normal = OwnedTabBarItemState.make()
    /// The look of the selected item.
    @objc let selected = OwnedTabBarItemState.make()
    /// The look of a disabled item.
    @objc let disabled = OwnedTabBarItemState.make()
    /// The look of an item with focus.
    @objc let focused = OwnedTabBarItemState.make()
}

@objc @implementation
extension UITabBarAppearance {
    /// The look of stacked items; setting keeps a copy.
    @objc var stackedLayoutAppearance: UITabBarItemAppearance {
        get { extras.stacked }
        set { extras.stacked = newValue.copied() }
    }
    /// The look of inline items.
    @objc var inlineLayoutAppearance: UITabBarItemAppearance {
        get { extras.inline }
        set { extras.inline = newValue.copied() }
    }
    /// The look of compact inline items.
    @objc var compactInlineLayoutAppearance: UITabBarItemAppearance {
        get { extras.compactInline }
        set { extras.compactInline = newValue.copied() }
    }
    /// The selection indicator's tint.
    @objc var selectionIndicatorTintColor: UIColor? {
        get { extras.selectionTint }
        set { extras.selectionTint = newValue }
    }
    /// The selection indicator's image.
    @objc var selectionIndicatorImage: UIImage? {
        get { extras.selectionImage }
        set { extras.selectionImage = newValue }
    }
    /// How stacked items are placed.
    @objc var stackedItemPositioning: UITabBar.ItemPositioning {
        get { extras.positioning }
        set { extras.positioning = newValue }
    }
    /// The width of centered items.
    @objc var stackedItemWidth: CGFloat {
        get { extras.itemWidth }
        set { extras.itemWidth = newValue }
    }
    /// The spacing of centered items.
    @objc var stackedItemSpacing: CGFloat {
        get { extras.itemSpacing }
        set { extras.itemSpacing = newValue }
    }
}

private final class OwnedBarButtonItemState: UIBarButtonItemStateAppearance, MadeByOwner {
    static func make() -> UIBarButtonItemStateAppearance { handOver(OwnedBarButtonItemState(), as: UIBarButtonItemStateAppearance.self) }
}

private final class OwnedTabBarItemState: UITabBarItemStateAppearance, MadeByOwner {
    static func make() -> UITabBarItemStateAppearance { handOver(OwnedTabBarItemState(), as: UITabBarItemStateAppearance.self) }
}
