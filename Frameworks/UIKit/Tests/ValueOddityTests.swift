import CoreGraphics
import Foundation
import ObjectiveC
import QuartzCore
import UIKit

// What views and values do that programs seldom ask for. Every expected value was recorded from the system's UIKit on Mac
// Catalyst 27.0 with the same calls; those that need a window were read in an application with a scene.

private func plain(_ text: String) -> String { text.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression) }

// MARK: Views

/// A view that counts how often it draws itself.
private final class CountingView: UIView {
    var drawn = 0
    override func draw(_ rect: CGRect) {
        drawn += 1
        UIColor.red.setFill()
        UIRectFill(rect)
    }
}

/// A view that draws itself does so once, and again only when it is marked: contents a program takes away stay away.
@MainActor func runBlankContentsTests() {
    func drawings(_ frame: CGRect, _ change: (CountingView) -> Void) -> [Int] {
        let view = CountingView(frame: frame)
        view.layer.displayIfNeeded()
        let first = view.drawn
        change(view)
        view.layer.displayIfNeeded()
        return [first, view.drawn, view.layer.contents == nil ? 0 : 1]
    }
    let fresh = CountingView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    check(fresh.layer.needsDisplay() && !UIView().layer.needsDisplay(), "a view that draws itself waits to be drawn from the start, and no other does")
    let cases: [(String, [Int], (CountingView) -> Void)] = [
        ("left alone", [1, 1, 1], { _ in }),
        ("without its contents", [1, 1, 0], { $0.layer.contents = nil }),
        ("without its contents, then wider", [1, 1, 0], { $0.layer.contents = nil; $0.frame.size.width = 20 }),
        ("without its contents, then marked", [1, 2, 1], { $0.layer.contents = nil; $0.setNeedsDisplay() }),
        ("given a background", [1, 2, 1], { $0.backgroundColor = .blue }),
        ("given no background", [1, 2, 1], { $0.backgroundColor = .clear }),
        ("at another scale", [1, 2, 1], { $0.contentScaleFactor = 3 }),
        ("at the same scale", [1, 1, 1], { $0.contentScaleFactor = $0.contentScaleFactor }),
        ("wider", [1, 1, 1], { $0.frame.size.width = 20 }),
        ("wider, where that redraws", [1, 2, 1], { $0.contentMode = .redraw; $0.frame.size.width = 20 }),
        ("with a tint", [1, 1, 1], { $0.tintColor = .red }),
        ("faded, cut, turned and moved", [1, 1, 1], {
            $0.alpha = 0.5
            $0.clipsToBounds = true
            $0.transform = CGAffineTransform(scaleX: 2, y: 2)
            $0.center.x = 30
        }),
    ]
    for (what, expected, change) in cases {
        let found = drawings(CGRect(x: 0, y: 0, width: 10, height: 10), change)
        check(found == expected, "QUIRK: a view that draws itself, \(what): \(expected) (here: \(found))")
    }
    check(drawings(.zero) { _ in } == [0, 0, 0] && drawings(.zero) { $0.frame.size = CGSize(width: 5, height: 5) } == [0, 0, 0],
          "one of no size draws nothing, and is not marked by a size")
}

/// A label that draws itself as its superclass does.
private final class OwnLabel: UILabel {
    override func draw(_ rect: CGRect) { super.draw(rect) }
}

/// A label is to be drawn again once its frame or its bounds have another size, and not when it moves or its layer is changed
/// without it. The framework's other controls show what they have after they were drawn with no size at all. (The system's are
/// made of views of their own, and their own layers are never marked; what is on the screen is the same.)
@MainActor func runResizedControlTests() {
    for label in [UILabel(), OwnLabel()] {
        label.text = "abc"
        label.layer.displayIfNeeded()
        check(!label.layer.needsDisplay() && label.layer.contents == nil, "a label of no size that was displayed has nothing and waits for nothing")
        let changes: [(String, Bool, () -> Void)] = [
            ("given a frame", true, { label.frame = CGRect(x: 0, y: 0, width: 60, height: 30) }), ("given a wider frame", true, { label.frame.size.width = 90 }),
            ("given the same frame", false, { label.frame = label.frame }), ("moved", false, { label.frame.origin.x = 10 }),
            ("given other bounds", true, { label.bounds.size.height = 20 }), ("scrolled", false, { label.bounds.origin.x = 5 }),
            ("resized by its layer", false, { label.layer.bounds.size.width = 70 }),
        ]
        for (name, marked, change) in changes {
            change()
            check(label.layer.needsDisplay() == marked, "QUIRK: a \(type(of: label)) \(name) is \(marked ? "" : "not ")to be drawn")
            label.layer.displayIfNeeded()
            check(label.layer.contents != nil, "a \(type(of: label)) \(name) has something to show")
        }
    }

    func controls() -> [(String, UIView)] {
        let label = UILabel(), field = UITextField(), button = UIButton(type: .system), progress = UIProgressView(), pages = UIPageControl(), slider = UISlider()
        let bar = UINavigationBar(), tools = UIToolbar(), text = UITextView()
        label.text = "abc"
        field.text = "abc"
        button.setTitle("abc", for: .normal)
        progress.progress = 0.5
        pages.numberOfPages = 3
        pages.pageIndicatorTintColor = .red
        slider.value = 0.5
        bar.items = [UINavigationItem(title: "abc")]
        tools.items = [UIBarButtonItem(title: "abc", style: .plain, target: nil, action: nil)]
        text.text = "abc"
        return [("label", label), ("text field", field), ("button", button), ("progress view", progress), ("page control", pages), ("slider", slider),
                ("segmented control", UISegmentedControl(items: ["a", "b"])), ("navigation bar", bar), ("toolbar", tools), ("text view", text)]
    }
    func picture(_ view: UIView) -> Data? {
        UIGraphicsImageRenderer(size: view.bounds.size).image { _ in _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true) }.cgImage?.dataProvider?.data as Data?
    }
    let size = CGRect(x: 0, y: 0, width: 120, height: 44)
    for ((name, collapsed), (_, fresh)) in zip(controls(), controls()) {
        let first = UIView(frame: size), second = UIView(frame: size)
        collapsed.frame = .zero
        first.addSubview(collapsed)
        _ = picture(first)
        collapsed.frame = size
        fresh.frame = size
        second.addSubview(fresh)
        let shown = picture(first)
        check(shown?.contains { $0 != 0 } == true && shown == picture(second), "a \(name) drawn with no size and then given one shows what a new one does")
    }
}

/// A hierarchy drawn into an image leaves such a view blank too, as it does in an application on the system.
@MainActor func runBlankDrawingTests() {
    let blank = CountingView(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    func shows() -> Bool {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { _ in _ = blank.drawHierarchy(in: blank.bounds, afterScreenUpdates: true) }
        return (image.cgImage?.dataProvider?.data as Data?)?.contains { $0 != 0 } == true
    }
    check(shows() && blank.drawn == 1, "a view that draws itself shows in an image of it")
    blank.layer.contents = nil
    check(!shows() && blank.drawn == 1 && blank.layer.contents == nil, "QUIRK: one whose contents were taken away shows nothing and is not drawn again")
    blank.setNeedsDisplay()
    check(shows() && blank.drawn == 2, "until it is marked")
}

/// The interface style a view overrides is in its archive, under the system's key; its other overrides are not.
@MainActor func runViewStyleArchiveTests() {
    func written(_ view: UIView) -> (text: String, read: UIView?) {
        let archiver = NSKeyedArchiver(requiringSecureCoding: false)
        archiver.outputFormat = .xml
        archiver.encode(view, forKey: "root")
        let reader = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
        reader?.requiresSecureCoding = false
        return (String(decoding: archiver.encodedData, as: UTF8.self), reader?.decodeObject(forKey: "root") as? UIView)
    }
    let key = "<key>UIViewLocalOverrideTraitCollection</key>"
    for style in [UIUserInterfaceStyle.dark, .light] {
        for view in [UIView(), UILabel()] {
            view.overrideUserInterfaceStyle = style
            let (text, read) = written(view)
            check(text.contains(key) && read?.overrideUserInterfaceStyle == style, "\(type(of: view)): an overridden style \(style.rawValue) is archived and read back")
        }
    }
    let (text, read) = written(UIView())
    check(!text.contains(key) && read?.overrideUserInterfaceStyle == .unspecified, "a view that overrides none writes none")
    guard #available(iOS 17.0, macCatalyst 17.0, *) else { return }
    let view = UIView()
    view.traitOverrides.layoutDirection = .rightToLeft
    check(!written(view).text.contains(key), "QUIRK: a direction that a view overrides is not archived")
    view.traitOverrides.userInterfaceStyle = .dark
    let both = written(view)
    check(both.text.contains(key) && both.read?.overrideUserInterfaceStyle == .dark && both.read?.traitOverrides.contains(UITraitLayoutDirection.self) == false,
          "QUIRK: of two overrides the style alone is")
}

// MARK: Shapes

/// A shape with its edges moved, as Objective-C asks for it.
private func moved(_ shape: NSObject, _ top: CGFloat, _ left: CGFloat, _ bottom: CGFloat, _ right: CGFloat) -> NSObject {
    typealias Inset = @convention(c) (NSObject, Selector, UIEdgeInsets) -> NSObject
    let selector = NSSelectorFromString("shapeByApplyingInsets:")
    return unsafeBitCast(shape.method(for: selector), to: Inset.self)(shape, selector, UIEdgeInsets(top: top, left: left, bottom: bottom, right: right))
}

/// Shapes inset more than once, out and past the middle.
@MainActor func runShapeInsetTests() {
    guard #available(iOS 26.0, macCatalyst 26.0, *) else { return }
    let type: AnyObject = NSClassFromString("UIShape")!
    func shape(_ name: String, _ object: Any? = nil) -> NSObject { type.perform(NSSelectorFromString(name), with: object)!.takeUnretainedValue() as! NSObject }
    func rounded(_ radius: CGFloat) -> NSObject {
        typealias Rect = @convention(c) (AnyObject, Selector, CGRect, CGFloat) -> NSObject
        let selector = NSSelectorFromString("fixedRectShapeWithRect:cornerRadius:")
        return unsafeBitCast(type.method(for: selector), to: Rect.self)(type, selector, CGRect(x: 0, y: 0, width: 40, height: 20), radius)
    }
    let context = madeWithNothing(NSClassFromString("UIShapeResolutionContext") as! NSObject.Type)
    func resolved(_ shape: NSObject) -> NSObject { shape.perform(NSSelectorFromString("resolvedShapeInContext:"), with: context)!.takeUnretainedValue() as! NSObject }
    func expect(_ shape: NSObject, _ text: String, _ what: String) {
        let found = resolved(shape).description
        check(found == "UIShape.Resolved.rect(frame: \(text)", "\(what) is \(text) (here: \(found))")
    }
    let rect = shape("rectShape"), capsule = shape("capsuleShape")
    let twice = moved(moved(rect, 1, 1, 1, 1), 2, 2, 2, 2)
    check(twice.description == "UIShape.inset(UIEdgeInsets(top: 2.0, left: 2.0, bottom: 2.0, right: 2.0), UIShape.inset(UIEdgeInsets(top: 1.0, left: 1.0, bottom: 1.0, right: 1.0), UIShape.rect",
          "QUIRK: a shape inset twice is one inset shape inside the other: \(twice)")
    check(moved(capsule, 0, 0, 0, 0).description == "UIShape.inset(UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0), UIShape.capsule", "and so is one inset by nothing")
    check(!twice.isEqual(moved(rect, 3, 3, 3, 3)) && twice.isEqual(moved(moved(rect, 1, 1, 1, 1), 2, 2, 2, 2)) && !moved(rect, 0, 0, 0, 0).isEqual(rect),
          "two insets are not equal to their sum, nor is none to no inset")
    check(moved(rect, 1, 1, 1, 1).hash != rect.hash && moved(rect, 1, 1, 1, 1).hash == moved(rect, 1, 1, 1, 1).hash, "the hash tells an inset shape from the shape")

    let small = rounded(8), large = rounded(80)
    expect(moved(moved(small, 1, 1, 1, 1), 2, 2, 2, 2), "(3.0, 3.0, 34.0, 14.0), cornerRadius: 5.0)", "a rounded rectangle inset twice")
    expect(moved(moved(small, 1, 2, 3, 4), 4, 3, 2, 1), "(5.0, 5.0, 30.0, 10.0), cornerRadius: 6.0)", "one whose corners lose the smallest inset of each")
    expect(moved(small, 5, 5, 5, 5), "(5.0, 5.0, 30.0, 10.0), cornerRadius: 3.0)", "one of the same edges in one step")
    expect(moved(small, -3, -3, -3, -3), "(-3.0, -3.0, 46.0, 26.0), cornerRadius: 11.0)", "one moved out")
    expect(moved(moved(small, 10, 10, 10, 10), -10, -10, -10, -10), "(0.0, 0.0, 40.0, 20.0))", "one whose corners became square")
    expect(moved(small, 30, 30, 30, 30), "(30.0, 30.0, -20.0, -40.0))", "one whose edges passed one another")
    expect(large, "(0.0, 0.0, 40.0, 20.0), cornerRadius: 80.0)", "one with corners of more than half its side")
    expect(moved(large, 30, 30, 30, 30), "(30.0, 30.0, -20.0, -40.0), cornerRadius: 50.0)", "the same one turned inside out")
    expect(moved(moved(large, 30, 30, 30, 30), -28, -28, -28, -28), "(2.0, 2.0, 36.0, 16.0), cornerRadius: 78.0)", "and back")
    expect(moved(shape("circleShape"), 1, 2, 3, 4), "(2.0, 1.0, -6.0, -4.0))", "a circle in nothing")
    let again = moved(moved(resolved(small), 2, 2, 2, 2), 3, 3, 3, 3)
    check(again.description == "UIShape.Resolved.rect(frame: (5.0, 5.0, 30.0, 10.0), cornerRadius: 3.0)", "a resolved shape is inset again: \(again)")
    let outline = resolved(large).value(forKey: "path") as? UIBezierPath
    check(outline?.bounds == CGRect(x: 0, y: 0, width: 40, height: 20), "corners that do not fit are drawn as round as they can be: \(outline?.bounds as Any)")

    let oval = UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: 40, height: 20)), cut = resolved(moved(shape("shapeWithBezierPath:", oval), 1, 2, 3, 4))
    check((cut.value(forKey: "path") as? UIBezierPath)?.bounds == oval.bounds && (cut.value(forKey: "boundingRect") as? NSValue)?.cgRectValue == CGRect(x: 2, y: 1, width: 34, height: 16),
          "QUIRK: insets move the bounding rectangle of a path's shape and not the path")
}

// MARK: Colors, settings and corners

/// A subclass of UIColor with a Core Graphics color and nothing else, as Objective-C code writes one.
private let blueInDisguise: UIColor.Type = {
    let type = objc_allocateClassPair(UIColor.self, "BlueInDisguise", 0) as! UIColor.Type
    let blue = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
    let body: @convention(block) (UIColor) -> Unmanaged<CGColor> = { _ in Unmanaged.passUnretained(blue) }
    class_addMethod(type, NSSelectorFromString("CGColor"), imp_implementationWithBlock(body), "^{CGColor=}@:")
    objc_registerClassPair(type)
    return type
}()

/// A color whose class gives a Core Graphics color can be a view's, and still not be set itself.
@MainActor func runColorSubclassTests() {
    let color = madeWithNothing(blueInDisguise)
    for (name, work) in [("fill", { color.setFill() }), ("stroke", { color.setStroke() }), ("fill and stroke", { color.set() })] as [(String, () -> Void)] {
        check(raisesInChild(work), "QUIRK: a color whose class gives a CGColor is not set as the \(name) color")
        check(raisesInChild { UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in work() } }, "nor is it in a context: \(name)")
    }
    check(color.perform(NSSelectorFromString("colorWithAlphaComponent:"), with: nil) == nil, "QUIRK: it has no fainter form")
    check(!UIColor.blue.isEqual(color) && raisesInChild { _ = color.isEqual(UIColor.blue) }, "no color is equal to it, and it is not compared")
    let view = UIView()
    view.backgroundColor = color
    check(view.layer.backgroundColor?.components == [0, 0, 1, 1], "a view takes its CGColor")
}

/// Notification settings made with nothing, corners read without secure coding, and a font descriptor made with nothing.
@available(iOS, deprecated: 10.0)
@MainActor func runValueOddityTests() {
    let empty = madeWithNothing(UIUserNotificationSettings.self), none = UIUserNotificationSettings(types: [], categories: nil)
    check(!empty.isEqual(madeWithNothing(UIUserNotificationSettings.self)) && !empty.isEqual(empty) && !empty.isEqual(none) && !none.isEqual(empty),
          "QUIRK: notification settings made with init are equal to none, nor to themselves")
    check(none.isEqual(UIUserNotificationSettings(types: [], categories: [])) && empty.hash == none.hash, "settings made with no types and categories are equal")

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let capsule = (NSClassFromString("UICornerConfiguration")! as AnyObject).perform(NSSelectorFromString("capsuleConfiguration"))!.takeUnretainedValue() as! NSObject
        let data = try! NSKeyedArchiver.archivedData(withRootObject: capsule, requiringSecureCoding: false)
        func read(securely: Bool) -> NSObject? {
            let reader = try! NSKeyedUnarchiver(forReadingFrom: data)
            reader.requiresSecureCoding = securely
            return securely ? reader.decodeObject(of: [type(of: capsule)], forKey: NSKeyedArchiveRootObjectKey) as? NSObject
                : reader.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? NSObject
        }
        check(raisesInChild { _ = read(securely: false) }, "QUIRK: a corner configuration is not read without secure coding")
        check(read(securely: true)?.isEqual(capsule) == true, "and is read with it")
    }

    // On several threads at once, as text is laid out.
    nonisolated(unsafe) var failed = false
    DispatchQueue.concurrentPerform(iterations: 200) { _ in
        autoreleasepool {
            let descriptor = madeWithNothing(UIFontDescriptor.self)
            let right = descriptor.fontAttributes.isEmpty && descriptor.pointSize == 0 && descriptor.postscriptName == "Helvetica"
                && descriptor.withSize(3).pointSize == 3 && descriptor.withFamily("Menlo").fontAttributes.count == 1
                && descriptor.withDesign(.serif) == nil && descriptor.isEqual(UIFontDescriptor(fontAttributes: [:]))
                && UIFont(descriptor: descriptor, size: 12).pointSize == 12 && !descriptor.matchingFontDescriptors(withMandatoryKeys: nil).isEmpty
                && (try? NSKeyedArchiver.archivedData(withRootObject: descriptor, requiringSecureCoding: true)) != nil
            if !right { failed = true }
        }
    }
    check(!failed, "a font descriptor made with nothing stands for Helvetica wherever it is used")
}

// MARK: Images

/// The traits of an image that has a configuration.
@MainActor func runConfiguredImageTests() {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    let image = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 4), format: format).image { _ in }
    func around(_ style: String = "Light", _ category: String = "L", _ width: String = "Regular", _ idiom: String = "Phone") -> String {
        "traits=(UserInterfaceIdiom = \(idiom), DisplayScale = 2, DisplayGamut = sRGB, HorizontalSizeClass = \(width), VerticalSizeClass = Regular, "
            + "UserInterfaceStyle = \(style), UserInterfaceLayoutDirection = LTR, PreferredContentSizeCategory = \(category), AccessibilityContrast = Normal)"
    }
    func traits(_ list: UITraitCollection...) -> UITraitCollection { UITraitCollection(traitsFrom: list) }
    let current = traits(UITraitCollection(userInterfaceIdiom: .phone), UITraitCollection(displayScale: 2), UITraitCollection(displayGamut: .SRGB),
                         UITraitCollection(horizontalSizeClass: .regular), UITraitCollection(verticalSizeClass: .regular), UITraitCollection(userInterfaceStyle: .light),
                         UITraitCollection(layoutDirection: .leftToRight), UITraitCollection(preferredContentSizeCategory: .large),
                         UITraitCollection(accessibilityContrast: .normal), UITraitCollection(userInterfaceLevel: .base))
    func expect(_ made: UIImage?, _ text: String, _ what: String) {
        let found = made?.configuration?.description ?? "nil"
        check(found == text, "QUIRK: \(what) has \(text) (here: \(found))")
    }
    let sized = UIImage.SymbolConfiguration(pointSize: 3)
    current.performAsCurrent {
        expect(image, "traits=(DisplayScale = 2)", "an image that was given none")
        let configured = image.withConfiguration(sized)
        expect(configured, "pointSize=3, " + around(), "one given a size")
        check(plain(configured.description) == "<UIImage:P anonymous {3, 4} config=<pointSize=3, \(around())> renderingMode=automatic(original)>", "and says so: \(configured)")
        check(configured.traitCollection.userInterfaceIdiom == .phone && configured.symbolConfiguration != nil && image.symbolConfiguration == nil,
              "an image that is no symbol has a symbol's configuration once it was given one")
        let dark = image.withConfiguration(UITraitCollection(userInterfaceStyle: .dark).imageConfiguration)
        expect(dark, around("Dark"), "one given a style")
        check(dark.traitCollection.userInterfaceStyle == .dark && dark.symbolConfiguration == nil, "whose traits have it")
        let other = traits(UITraitCollection(forceTouchCapability: .available), UITraitCollection(legibilityWeight: .bold), UITraitCollection(userInterfaceLevel: .elevated),
                           UITraitCollection(preferredContentSizeCategory: .small), UITraitCollection(userInterfaceIdiom: .pad))
        expect(image.withConfiguration(sized.withTraitCollection(other)), "pointSize=3, " + around("Light", "S", "Regular", "Pad"), "one given traits that are not an image's")
        expect(configured.withConfiguration(UIImage.SymbolConfiguration(weight: .bold)), "weight=Bold, " + around(), "one given another configuration")
        expect(configured.applyingSymbolConfiguration(UIImage.SymbolConfiguration(weight: .bold)), "pointSize=3, weight=Bold, " + around(), "one given more of it")
        expect(UIImage(systemName: "star"), around(), "a symbol")
        expect(UIImage(systemName: "star", withConfiguration: sized), "pointSize=3, " + around(), "a symbol of a size")
    }
    var kept: UIImage?
    traits(current, UITraitCollection(horizontalSizeClass: .compact)).performAsCurrent { kept = image.withConfiguration(sized) }
    expect(kept, "pointSize=3, " + around("Light", "L", "Compact"), "one given a size where the width is compact, asked elsewhere,")
}
