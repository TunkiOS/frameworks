import Foundation
import UIKit

// UIButton, UIButtonConfiguration and UIBackgroundConfiguration. Values
// marked "observed" were read from the system's UIKit on Mac Catalyst 27.0
// through the same calls.

func runButtonTests() {
    runButtonStateValueTests()
    runButtonKindTests()
    runButtonGeometryTests()
    runButtonActionTests()
    runButtonConfigurationTests()
    runBackgroundConfigurationTests()
    runBackgroundPresetTests()
}

func runButtonStateValueTests() {
    let button = UIButton(type: .custom)
    button.setTitle("N", for: .normal)
    button.setTitle("H", for: .highlighted)
    button.setTitle("S", for: .selected)
    // Observed: states without their own title take the highlighted one when
    // highlighted and not selected, else the normal one.
    let expected: [(UInt, String)] = [(0, "N"), (1, "H"), (4, "S"), (2, "N"), (5, "N"), (6, "N"), (8, "N"), (3, "H")]
    for (state, title) in expected {
        check(button.title(for: UIControl.State(rawValue: state)) == title, "title for state \(state)")
    }
    check(button.currentTitle == "N", "current title")
    button.isHighlighted = true
    check(button.currentTitle == "H", "current title follows the state")
    button.isHighlighted = false
    button.isSelected = true
    check(button.currentTitle == "S", "selected title")
    button.setTitle(nil, for: .selected)
    check(button.currentTitle == "N", "a removed title falls back")

    // Observed: a custom button's title color is white in every state; no shadow color.
    check(button.titleColor(for: .normal) == .white && button.titleColor(for: .disabled) == .white
          && button.titleColor(for: .highlighted) == .white, "custom title colors")
    check(button.titleShadowColor(for: .normal) == nil, "no shadow color")
    button.setTitleColor(.red, for: .normal)
    check(button.titleColor(for: .disabled) == .red && button.currentTitleColor == .red, "a set color falls back")
    check(button.image(for: .normal) == nil && button.backgroundImage(for: .normal) == nil
          && button.attributedTitle(for: .normal) == nil, "no images or attributed titles")
    let attributed = NSAttributedString(string: "A")
    button.setAttributedTitle(attributed, for: .normal)
    check(button.attributedTitle(for: .highlighted)?.string == "A", "attributed titles fall back")
}

func runButtonKindTests() {
    // Observed: a plain or framed button is custom; rounded rect makes a system button.
    check(UIButton().buttonType == .custom && UIButton(frame: .zero).buttonType == .custom, "custom by default")
    check(UIButton(type: .system).buttonType == .system, "system")
    check(UIButton(type: .roundedRect).buttonType == .system, "rounded rect is system")
    check(UIButton(type: .close).buttonType == .close, "close")
    let button = UIButton(type: .custom)
    check(button.contentEdgeInsets.top == 0 && button.contentEdgeInsets.left == 0 && button.__configuration == nil, "no insets or configuration")
    check(button.role == .normal && !button.changesSelectionAsPrimaryAction && button.automaticallyUpdatesConfiguration, "defaults")
    // Observed: the image adjusts when highlighted and disabled; middle truncation; no shadow offset.
    check(button.adjustsImageWhenHighlighted && button.adjustsImageWhenDisabled && !button.showsTouchWhenHighlighted
          && !button.reversesTitleShadowWhenHighlighted, "image adjustments")
    check(button._compatTitleLineBreakMode == .byTruncatingMiddle && button._compatTitleShadowOffset == .zero, "line break and shadow")
    // Observed: the custom font is 18 points, the system one 15.
    check(button._compatTitleFont.pointSize == 18 && UIButton(type: .system)._compatTitleFont.pointSize == 15, "fonts")
}

func runButtonGeometryTests() {
    let button = UIButton(type: .custom)
    button.frame = CGRect(x: 0, y: 0, width: 200, height: 50)
    // Observed: the content sits 6 points inside the top and bottom.
    let content = button.contentRect(forBounds: button.bounds)
    check(content == CGRect(x: 0, y: 6, width: 200, height: 38), "content rect \(content)")
    check(button.backgroundRect(forBounds: button.bounds) == button.bounds, "background rect")
    let image = button.imageRect(forContentRect: content)
    check(image.size == .zero && image.midX == 100 && image.midY == 25, "an empty image sits in the middle: \(image)")
    // Observed: an empty custom button is 30 wide, a line of its font plus 12 high.
    let empty = button.sizeThatFits(.zero)
    check(empty.width == 30 && empty.height == ceil(button._compatTitleFont.lineHeight) + 12, "empty size \(empty)")
    button.setTitle("Hello", for: .normal)
    let title = button.titleRect(forContentRect: content)
    check(abs(title.midX - 100) <= 0.5 && abs(title.midY - 25) <= 0.5 && title.width > 0, "the title is centered: \(title)")
    let fitted = button.sizeThatFits(.zero)
    check(fitted.width == title.width && fitted.height == title.height + 12, "fits the title: \(fitted) \(title)")
    button.contentEdgeInsets = UIEdgeInsets(top: 1, left: 10, bottom: 1, right: 10)
    check(button.sizeThatFits(.zero).width == title.width + 20, "content insets widen the button")
    check(button.sizeThatFits(.zero).height == title.height + 2, "and take the place of the room around the title: \(button.sizeThatFits(.zero))")
    button.contentHorizontalAlignment = .left
    let left = button.titleRect(forContentRect: button.contentRect(forBounds: button.bounds))
    check(left.minX == 10, "left aligned title: \(left)")

    // Observed: with an image, a background or insets there is no room around the content, and no least width.
    func made(_ title: String?, image: CGSize? = nil, background: CGSize? = nil, insets: UIEdgeInsets = .zero) -> UIButton {
        let button = UIButton(type: .custom)
        func picture(_ size: CGSize) -> UIImage { UIGraphicsImageRenderer(size: size).image { _ in } }
        button.titleLabel?.font = UIFont(name: "Helvetica", size: 20)!
        button.setTitle(title, for: .normal)
        button.setImage(image.map(picture), for: .normal)
        button.setBackgroundImage(background.map(picture), for: .normal)
        button.contentEdgeInsets = insets
        return button
    }
    func expect(_ button: UIButton, size: CGSize, title: CGRect, image: CGRect, _ what: String) {
        let found = button.intrinsicContentSize, content = button.contentRect(forBounds: CGRect(origin: .zero, size: found))
        let places = (button.titleRect(forContentRect: content), button.imageRect(forContentRect: content))
        check(found == size && places.0 == title && places.1 == image, "\(what): \(found) \(places)")
    }
    func rect(_ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> CGRect { CGRect(x: x, y: y, width: width, height: height) }
    let small = CGSize(width: 12, height: 10), tall = CGSize(width: 12, height: 40)
    expect(made("Hello"), size: CGSize(width: 46, height: 36), title: rect(0, 6, 46, 24), image: rect(0, 18, 0, 0), "a title")
    expect(made("i"), size: CGSize(width: 30, height: 36), title: rect(12.5, 6, 5, 24), image: rect(12.5, 18, 0, 0), "a short title")
    expect(made("Hello", image: small), size: CGSize(width: 58, height: 24), title: rect(12, 0, 46, 24), image: rect(0, 7, 12, 10), "a title and a small image")
    expect(made("Hello", image: tall), size: CGSize(width: 58, height: 40), title: rect(12, 8, 46, 24), image: rect(0, 0, 12, 40), "a title and a tall image")
    expect(made(nil, image: small), size: CGSize(width: 12, height: 24), title: .zero, image: rect(0, 7, 12, 10), "a small image")
    expect(made(nil, image: tall), size: CGSize(width: 12, height: 40), title: .zero, image: rect(0, 0, 12, 40), "a tall image")
    expect(made("Hello", insets: UIEdgeInsets(top: 1, left: 0, bottom: 0, right: 0)), size: CGSize(width: 46, height: 25), title: rect(0, 1, 46, 24), image: rect(0, 13, 0, 0), "an inset above")
    expect(made("i", insets: UIEdgeInsets(top: 0, left: 2, bottom: 0, right: 0)), size: CGSize(width: 7, height: 24), title: rect(2, 0, 5, 24), image: rect(2, 12, 0, 0), "an inset at the left")
    expect(made(nil, insets: UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4)), size: CGSize(width: 6, height: 28), title: .zero, image: rect(2, 13, 0, 0), "insets around nothing")
    expect(made("Hello", background: CGSize(width: 5, height: 60)), size: CGSize(width: 46, height: 60), title: rect(0, 18, 46, 24), image: rect(0, 30, 0, 0), "a background")
}

final class ButtonCounter: NSObject {
    var count = 0
    @objc func tapped(_ sender: Any) { count += 1 }
}

func runButtonActionTests() {
    var ran = 0
    let action = makeAction("Act", image: nil, identifier: nil) { _ in ran += 1 }
    let button = UIButton(frame: .zero, primaryAction: action)
    // Observed: the primary action's title becomes the normal title; the button stays custom.
    check(button.title(for: .normal) == "Act" && button.buttonType == .custom, "primary action title")
    button.sendActions(for: .primaryActionTriggered)
    check(ran == 1, "the primary action runs")

    // Observed: changing selection as the primary action toggles on touch up inside.
    let toggle = UIButton(type: .custom)
    toggle.changesSelectionAsPrimaryAction = true
    toggle.sendActions(for: .primaryActionTriggered)
    check(!toggle.isSelected, "primary action alone does not select")
    toggle.sendActions(for: .touchUpInside)
    check(toggle.isSelected, "touch up inside selects")
    toggle.sendActions(for: .touchUpInside)
    check(!toggle.isSelected, "and deselects")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
    let tapped = UIButton(type: .system)
    tapped.frame = CGRect(x: 10, y: 10, width: 100, height: 40)
    window.addSubview(tapped)
    window.makeKeyAndVisible()
    let counter = ButtonCounter()
    tapped.addTarget(counter, action: #selector(ButtonCounter.tapped(_:)), for: .touchUpInside)
    let finger = Finger(window, 30, 30, at: 1)
    check(tapped.isHighlighted, "a touch highlights the button")
    finger.up(at: 2)
    check(counter.count == 1 && !tapped.isHighlighted, "a tap sends touch up inside")
}

func runButtonConfigurationTests() {
    // Observed: every style starts with medium insets of 7 and 12, an image
    // padding of 0, a title padding of 1 and leading image placement.
    let plain = __UIButtonConfiguration.plain()
    check(same(plain.contentInsets, 7, 12), "medium insets")
    check(plain.imagePadding == 0 && plain.titlePadding == 1 && plain.imagePlacement == .leading, "paddings")
    check(plain.cornerStyle == .dynamic && plain.buttonSize == .medium && plain.macIdiomStyle == .automatic
          && plain.titleAlignment == .automatic && plain.indicator == .automatic, "enums")
    check(plain.baseForegroundColor == nil && plain.baseBackgroundColor == nil && plain.title == nil, "no colors or title")
    check(plain.background.cornerRadius == 17 && plain.background.strokeWidth == 1
          && plain.background.backgroundColor == .clear, "the button background")
    check(plain.automaticallyUpdateForSelection, "plain follows the selection")
    check(!__UIButtonConfiguration.filled().automaticallyUpdateForSelection
          && !__UIButtonConfiguration.borderedProminent().automaticallyUpdateForSelection, "filled does not")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let glass = __UIButtonConfiguration.glass()
        check(glass.cornerStyle == .capsule && glass.background.cornerRadius == 5.95, "glass is a capsule")
    }

    // Observed: setting the size resets the insets.
    plain.contentInsets = NSDirectionalEdgeInsets(top: 1, leading: 2, bottom: 3, trailing: 4)
    plain.buttonSize = .small
    check(same(plain.contentInsets, 5, 10), "small insets")
    plain.buttonSize = .large
    check(same(plain.contentInsets, 15, 20), "large insets")
    plain.contentInsets = .zero
    plain.setDefaultContentInsets()
    check(plain.contentInsets.top == 15, "default insets come back")

    // Observed: titles replace each other; copies are equal, hash alike, own their background.
    let titled = __UIButtonConfiguration.plain()
    titled.title = "x"
    let copy = titled.copy() as! __UIButtonConfiguration
    check(copy !== titled && copy.isEqual(titled) && copy.hash == titled.hash, "copies are equal")
    check(copy.background !== titled.background, "copies own their background")
    copy.title = "y"
    check(!copy.isEqual(titled) && titled.title == "x", "copies change apart")
    titled.attributedTitle = NSAttributedString(string: "att")
    check(titled.title == "att", "the attributed title replaces the title")
    titled.title = "t2"
    check(titled.attributedTitle?.string == "t2", "and the other way round")

    // Observed: an updated configuration's background follows the tint and state.
    let button = UIButton(__configuration: __UIButtonConfiguration.filled(), primaryAction: nil)
    check(button.buttonType == .system && button.title(for: .normal) == nil, "a configured button is a system button")
    // Observed: with no tint set anywhere, the tint is the system blue, red 0, green 0.533, blue 1.
    let tint: [CGFloat] = [0, 0x88 / 255, 1]
    let filled = button.__configuration!
    check(componentsMatch(colorComponents(filled.updatedConfiguration(for: button).background.backgroundColor), tint + [1]), "filled uses the tint")
    button.isHighlighted = true
    check(componentsMatch(colorComponents(filled.updatedConfiguration(for: button).background.backgroundColor), tint + [0.75]), "highlighted fades")
    button.isHighlighted = false
    button.isEnabled = false
    let disabled = filled.updatedConfiguration(for: button).background.backgroundColor
    check(disabled == UIColor(red: 120 / 255, green: 120 / 255, blue: 128 / 255, alpha: 0.12), "disabled is gray")
    let plainButton = UIButton(__configuration: __UIButtonConfiguration.plain(), primaryAction: nil)
    check(__UIButtonConfiguration.plain().updatedConfiguration(for: plainButton).background.backgroundColor == .clear, "plain stays clear")
    check(componentsMatch(colorComponents(__UIButtonConfiguration.tinted().updatedConfiguration(for: plainButton).background.backgroundColor), tint + [0.18]), "tinted")
    check(__UIButtonConfiguration.gray().updatedConfiguration(for: plainButton).background.backgroundColor
          == UIColor(red: 120 / 255, green: 120 / 255, blue: 128 / 255, alpha: 0.16), "gray")

    // A button keeps a copy of its configuration and its own titles.
    let system = UIButton(type: .system)
    system.setTitle("Hi", for: .normal)
    let given = __UIButtonConfiguration.plain()
    system.__configuration = given
    check(system.__configuration !== given && system.__configuration!.isEqual(given), "the configuration is copied")
    check(system.title(for: .normal) == "Hi" && system.__configuration?.title == nil, "titles stay apart")
    system.__configuration = nil
    check(system.title(for: .normal) == "Hi", "removing the configuration keeps the title")

    var updates = 0
    system.configurationUpdateHandler = { _ in updates += 1 }
    system.layoutIfNeeded()
    check(updates == 1, "the handler runs at layout")
    system.updateConfiguration()
    check(updates == 2, "and when asked")
}

/// Whether insets are a vertical and a horizontal amount.
func same(_ insets: NSDirectionalEdgeInsets, _ vertical: CGFloat, _ horizontal: CGFloat) -> Bool {
    insets.top == vertical && insets.bottom == vertical && insets.leading == horizontal && insets.trailing == horizontal
}

func runBackgroundConfigurationTests() {
    // Observed: clear has a clear color, square corners, no insets and no stroke.
    let clear = __UIBackgroundConfiguration.clear()
    check(clear.backgroundColor == .clear && clear.cornerRadius == 0 && clear.strokeWidth == 0 && clear.strokeOutset == 0
          && same(clear.backgroundInsets, 0, 0), "clear")
    check(clear.isEqual(clear.copy()), "copies are equal")
    check(clear.resolvedBackgroundColor(forTintColor: .red) == .clear, "a set color wins over the tint")
    clear.backgroundColor = nil
    clear.strokeColor = nil
    // Observed: with no color the tint is used, through the transformer.
    check(clear.resolvedBackgroundColor(forTintColor: .red) == .red && clear.resolvedStrokeColor(forTintColor: .red) == .red, "the tint")
    clear.backgroundColorTransformer = { $0.withAlphaComponent(0.5) }
    check(clear.resolvedBackgroundColor(forTintColor: .red) == UIColor.red.withAlphaComponent(0.5), "the transformer")
    check(!clear.isEqual(__UIBackgroundConfiguration.clear()), "changes break equality")
}

/// Observed: what each class factory starts with on Mac Catalyst 27.0. Every
/// one has a clear stroke color, no stroke, no insets, no transformers and no
/// image, effect or view; they differ in the fill color and the corners.
func runBackgroundPresetTests() {
    // A color's red, green, blue and alpha, as the system keeps white in
    // another color space than ours.
    func parts(_ color: UIColor?) -> [CGFloat]? {
        guard let color else { return nil }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return [r, g, b, a]
    }
    let white: [CGFloat] = [1, 1, 1, 1], clear: [CGFloat] = [0, 0, 0, 0]
    let recorded: [(String, () -> __UIBackgroundConfiguration, [CGFloat], CGFloat)] = [
        ("clear", { .clear() }, clear, 0),
        ("list cell", { .listCell() }, white, 0),
        ("list header", { .listHeader() }, clear, 0),
        ("list footer", { .listFooter() }, clear, 0),
        ("accompanied sidebar cell", { .listAccompaniedSidebarCell() }, clear, 26),
        ("plain cell", { .listPlainCell() }, white, 0),
        ("grouped cell", { .listGroupedCell() }, white, 0),
        ("sidebar cell", { .listSidebarCell() }, clear, 26),
        ("plain header and footer", { .listPlainHeaderFooter() }, clear, 0),
        ("grouped header and footer", { .listGroupedHeaderFooter() }, clear, 26),
        ("sidebar header", { .listSidebarHeader() }, clear, 26),
    ]
    for (name, make, color, radius) in recorded {
        let background = make()
        check(parts(background.backgroundColor) == color && background.cornerRadius == radius, "\(name): color and corners")
        check(parts(background.strokeColor) == clear && background.strokeWidth == 0 && background.strokeOutset == 0
              && same(background.backgroundInsets, 0, 0), "\(name): no stroke or insets")
        check(background.backgroundColorTransformer == nil && background.strokeColorTransformer == nil
              && background.image == nil && background.visualEffect == nil && background.customView == nil, "\(name): nothing else")
    }
}
