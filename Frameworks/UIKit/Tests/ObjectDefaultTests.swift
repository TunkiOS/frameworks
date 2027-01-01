import Foundation
import QuartzCore
import UIKit

// What an object made with nothing starts with, where that is not what its declaration leads one to expect. The values
// were read from the system's UIKit on Mac Catalyst 27.0.

/// Makes an object with `init`, though Swift may not offer it.
private func plain<Object: NSObject>(_ type: Object.Type) -> Object { (type as NSObject.Type).init() as! Object }

/// What an Objective-C program gets from a getter that is declared as never nil.
private func answer(_ object: NSObject, _ getter: String) -> AnyObject? {
    typealias Getter = @convention(c) (NSObject, Selector) -> Unmanaged<AnyObject>?
    let selector = NSSelectorFromString(getter)
    return unsafeBitCast(object.method(for: selector), to: Getter.self)(object, selector)?.takeUnretainedValue()
}

@MainActor func runObjectDefaultTests() {
    testPlainRendererContexts()
    testPlainEvents()
    testPlainScenes()
    testPlainAccessibility()
    testPlainTextKit()

    check(!plain(UIAlertAction.self).isEnabled && UIAlertAction(title: "a", style: .default, handler: nil).isEnabled, "QUIRK: an alert action made with init is disabled")

    let traits = UITraitCollection()
    check(answerFlag(traits, "resolvesNaturalAlignmentWithBaseWritingDirection"), "natural alignment follows the text's direction at first")
    check(answerFlag(UIView().traitCollection, "resolvesNaturalAlignmentWithBaseWritingDirection"), "in a view too")

    let reader = (NSClassFromString("UIImageReader") as! NSObject.Type).init()
    check((answer(reader, "configuration") as? NSObject)?.value(forKey: "prefersHighDynamicRange") as? Bool == true, "a reader made with init has a new configuration")
    let items = plain(UIActivityItemsConfiguration.self)
    check(items.itemProvidersForActivityItemsConfiguration.isEmpty, "an items configuration made with init has no items")
    let shared = UIActivityItemsConfiguration(objects: ["a" as NSString])
    check(shared.supportedInteractions.map(\.rawValue) == ["share", "copy"] && answer(shared, "applicationActivitiesForActivityItemsConfiguration") == nil,
          "QUIRK: one with items lets them be shared and copied, and has no activities of its own")
    check((answer(UIImage(), "imageAsset") as? UIImageAsset) != nil && UIImage().imageAsset != nil, "an image with no pixels has an asset")
    let image = UIImage()
    check(image.imageAsset === image.imageAsset, "the same one each time")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(plain(UIScrollEdgeEffect.self).style === UIScrollEdgeEffect.Style.automatic, "an edge effect made with init has the automatic style")
        let shape = plain(__UIResolvedShape.self)
        check(answer(shape, "shape") is __UIShape && shape.boundingRect == .zero, "a resolved shape made with init has a shape and no size")
    }

    // Archives that ask for secure coding of each class.
    check(UINavigationBarAppearance.supportsSecureCoding && UIToolbarAppearance.supportsSecureCoding && UITabBarAppearance.supportsSecureCoding
        && UIDeferredMenuElement.supportsSecureCoding, "bar appearances and deferred elements are securely coded")
    for appearance in [UINavigationBarAppearance(), UIToolbarAppearance(), UITabBarAppearance()] as [UIBarAppearance] {
        appearance.backgroundColor = .red
        let data = try? NSKeyedArchiver.archivedData(withRootObject: appearance, requiringSecureCoding: true)
        let back = data.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: type(of: appearance), from: $0) }
        check(back?.backgroundColor == UIColor.red, "\(type(of: appearance)) goes through a secure archive")
    }
}

private func answerFlag(_ object: NSObject, _ getter: String) -> Bool {
    typealias Getter = @convention(c) (NSObject, Selector) -> Bool
    let selector = NSSelectorFromString(getter)
    return unsafeBitCast(object.method(for: selector), to: Getter.self)(object, selector)
}

@MainActor private func testPlainRendererContexts() {
    for type in [UIGraphicsRendererContext.self, UIGraphicsImageRendererContext.self, UIGraphicsPDFRendererContext.self] {
        let context = plain(type)
        check(answer(context, "CGContext") == nil && answer(context, "format") == nil, "QUIRK: a \(type) made with init has no context and no format")
        context.fill(CGRect(x: 0, y: 0, width: 1, height: 1))
        context.fill(.zero, blendMode: .copy)
        context.stroke(.zero)
        context.stroke(.zero, blendMode: .copy)
        context.clip(to: .zero)
    }
    check(answer(plain(UIGraphicsImageRendererContext.self), "currentImage") == nil, "nor an image")
    check(plain(UIGraphicsPDFRendererContext.self).pdfContextBounds == .zero, "nor a page")
    var given = false
    _ = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { context in
        given = context.cgContext.width > 0 && context.format is UIGraphicsImageRendererFormat && context.currentImage.size == CGSize(width: 2, height: 2)
    }
    check(given, "the context a renderer gives has them all")
}

@MainActor private func testPlainEvents() {
    let event = UIEvent()
    check(event.type.rawValue == -1 && event.subtype == .none && event.timestamp == 0 && event.allTouches == nil, "QUIRK: an event made with init is of no kind")
    check(event.touches(for: UIWindow()) == nil && event.touches(for: UIView()) == nil, "and has no touches for anything")
    let touch = UITouch()
    check(touch.tapCount == 0 && touch.altitudeAngle == 0 && touch.majorRadius == 0 && touch.majorRadiusTolerance == 0 && touch.phase == .began,
          "QUIRK: a touch made with init has no taps and no size, and lies flat")
    let sent = UITouch._compatTouch(with: .began, windowLocation: .zero, timestamp: 1, tapCount: 1)
    check(sent.tapCount == 1 && sent.altitudeAngle == .pi / 2 && sent.majorRadius == 20 && sent.majorRadiusTolerance == 5, "a finger's touch has them")
}

@MainActor private func testPlainScenes() {
    let session = plain(UISceneSession.self)
    check(session.userInfo?.isEmpty == true, "QUIRK: a session's user info is empty at first, not nil")
    session.userInfo?["a"] = 1
    check(session.userInfo?["a"] as? Int == 1, "so a value can be added at once")
    session.userInfo = nil
    check(session.userInfo == nil, "and it can be set to nil")
    check(plain(UISceneConfiguration.self).role.rawValue == "UISceneSessionRoleNone", "QUIRK: a configuration made with init is for no role")
    check(UISceneConfiguration(name: "n", sessionRole: .windowApplication).role == .windowApplication, "one made for a role has it")
}

@MainActor private func testPlainAccessibility() {
    for object in [UIView(), NSObject(), UIBarButtonItem(), UIAccessibilityElement(accessibilityContainer: UIView())] as [NSObject] {
        check((answer(object, "accessibilityUserInputLabels") as? [String]) == [], "a \(type(of: object)) has no names to say, not nil")
    }
    let view = UIView()
    view.accessibilityUserInputLabels = ["Send", "Post"]
    check(view.accessibilityUserInputLabels == ["Send", "Post"], "names are kept")
    view.accessibilityUserInputLabels = nil
    check(view.accessibilityUserInputLabels.isEmpty, "and nil takes them away")
}

@MainActor private func testPlainTextKit() {
    // By its type: the class a Mac Catalyst program finds by the name may be AppKit's.
    check((NSTextLayoutFragment.self as NSObject.Type).perform(NSSelectorFromString("new")) == nil, "QUIRK: a layout fragment is not made without an element")
    let range = plain(NSTextRange.self), start = NSTextRange(location: NSTextContentStorage().documentRange.location)
    check(!range.isEmpty && !range.isEqual(to: plain(NSTextRange.self)) && range.isEqual(range), "QUIRK: a range made with init is not empty and equals only itself")
    check(!range.contains(start) && !range.contains(start.location) && !range.intersects(start) && !start.intersects(range) && !start.contains(range)
        && !start.isEqual(to: range), "it holds and meets nothing")
    check(range.intersection(start) == nil && range.description == "(null)...(null)", "and is nowhere")
    let text = NSTextContentStorage()
    text.attributedString = NSAttributedString(string: "abcdef")
    for other in [start, text.documentRange, plain(NSTextRange.self)] {
        check(range.union(other).description == "(null)...(null)" && other.union(range).description == "(null)...(null)", "QUIRK: a union with it is nowhere")
    }
    let element = plain(NSTextElement.self)
    check(element.elementRange == nil && element.childElements.isEmpty && element.isRepresentedElement && element.textContentManager == nil, "an element of nothing")
    let paragraph = plain(NSTextParagraph.self)
    check(paragraph.attributedString.length == 0 && paragraph.paragraphContentRange == nil && paragraph.paragraphSeparatorRange == nil, "a paragraph of nothing")
    let item = plain(NSTextListElement.self)
    check(item.contents == nil && item.markerAttributes == nil && item.childElements.isEmpty && !item.isRepresentedElement && item.attributedString.length == 0,
          "QUIRK: a list item without contents stands for nothing")
    let written = NSTextListElement(parent: nil, textList: NSTextList(markerFormat: .disc, options: 0), contents: NSAttributedString(string: "a"),
                                    markerAttributes: nil, children: nil)
    check(written.isRepresentedElement, "one with contents does")
    // What an item has of its own: contents, and attributes of its marker.
    let list = NSTextList(markerFormat: .disc, options: 0), empty = NSAttributedString()
    func made(_ contents: NSAttributedString?, _ marker: [NSAttributedString.Key: Any]?) -> NSTextListElement {
        NSTextListElement(parent: nil, textList: list, contents: contents, markerAttributes: marker, children: [written])
    }
    check(!made(nil, nil).isRepresentedElement && made(nil, nil).attributedString.length == 0, "an item with neither stands for nothing")
    for marked in [made(nil, [:]), NSTextListElement(contents: empty, markerAttributes: [:], textList: list, children: nil)] {
        check(marked.isRepresentedElement && marked.contents == nil && marked.attributedString.string == "\t\u{2022}\t\n", "QUIRK: marker attributes are enough for an item")
    }
    var reach = NSRange()
    check(made(nil, [.kern: 2]).attributedString.attribute(.kern, at: 0, effectiveRange: &reach) as? Int == 2 && reach == NSRange(location: 0, length: 4),
          "its line break has them too")
    check(made(empty, nil).isRepresentedElement && made(empty, nil).contents?.length == 0 && made(empty, nil).attributedString.string == "\t\u{2022}\t\n",
          "QUIRK: so are empty contents, in the initializer")
    let hollow = NSTextListElement(contents: empty, markerAttributes: nil, textList: list, children: [written])
    check(!hollow.isRepresentedElement && hollow.contents == nil && hollow.attributedString.length == 0, "QUIRK: the other way to make an item takes them as none")
    check(!NSTextListElement(contents: empty, markerAttributes: nil, textList: list, children: nil).isRepresentedElement, "with no children either")
    let line = plain(NSTextLineFragment.self)
    check(line.typographicBounds == .zero && line.glyphOrigin == .zero && line.characterRange == NSRange(location: 0, length: 0)
        && line.locationForCharacter(at: 0) == .zero && line.characterIndex(for: .zero) == 0 && line.fractionOfDistanceThroughGlyph(for: .zero) == 0, "a line of nothing")
    let selection = plain(NSTextSelection.self)
    check(selection.textRanges.isEmpty && selection.granularity == .character && selection.affinity == .upstream && !selection.isLogical, "QUIRK: a selection of nothing, upstream")
    let navigation = plain(NSTextSelectionNavigation.self)
    check(navigation.textSelectionDataSource == nil && navigation.deletionRanges(for: selection, direction: .forward, destination: .character, allowsDecomposition: false).isEmpty,
          "a navigation over nothing deletes nothing")
    let viewport = plain(NSTextViewportLayoutController.self)
    viewport.layoutViewport()
    viewport.adjustViewport(byVerticalOffset: 2)
    check(viewport.viewportRange == nil && viewport.textLayoutManager == nil && viewport.delegate == nil, "a viewport of nothing lays nothing out")
}

/// A view that draws a line one point wide and notes the scale it draws at.
private final class ScaleView: UIView {
    var scales: [CGFloat] = [], whenMoved: CGFloat?
    override func draw(_ rect: CGRect) {
        scales.append(UIGraphicsGetCurrentContext().map { abs($0.ctm.a) } ?? 0)
        UIColor.red.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 1, height: 1))
    }
    override func didMoveToWindow() { if window != nil { whenMoved = contentScaleFactor } }
}

/// The scale a view starts with, and what a window makes of it.
@MainActor func runContentScaleTests() {
    let screen = UIScreen.main.scale
    let plain = UIView(frame: CGRect(x: 0, y: 0, width: 4, height: 4)), drawing = ScaleView(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    check(plain.contentScaleFactor == 1 && plain.layer.contentsScale == 1 && drawing.contentScaleFactor == 1, "a new view's scale is 1")
    drawing.contentScaleFactor = 3
    check(drawing.contentScaleFactor == 3 && drawing.layer.contentsScale == 3, "a scale is kept while the view is in no window")
    drawing.contentScaleFactor = 0
    check(drawing.contentScaleFactor == 1, "QUIRK: 0 is 1 outside a window")

    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
    drawing.contentScaleFactor = 3
    window.addSubview(plain)
    window.addSubview(drawing)
    check(plain.contentScaleFactor == 1, "a view that draws nothing keeps its scale in a window")
    check(drawing.contentScaleFactor == screen && drawing.whenMoved == screen, "QUIRK: one that draws itself gets the screen's, before it hears of its window")
    drawing.contentScaleFactor = 1
    drawing.contentScaleFactor = 0
    plain.contentScaleFactor = 0
    check(drawing.contentScaleFactor == screen && plain.contentScaleFactor == 1, "QUIRK: 0 asks for the view's own scale")
    drawing.removeFromSuperview()
    check(drawing.contentScaleFactor == screen, "it keeps the scale as it leaves")

    // Drawn outside a window into a fine picture, a view is as sharp as the screen.
    let loose = ScaleView(frame: CGRect(x: 0, y: 0, width: 4, height: 4))
    func draw(at scale: CGFloat) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        _ = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4), format: format).image { _ in _ = loose.drawHierarchy(in: loose.bounds, afterScreenUpdates: true) }
    }
    draw(at: 1)
    draw(at: 2)
    draw(at: 1)
    check(loose.scales == [1, screen] && loose.contentScaleFactor == 1, "a loose view is drawn again only for a finer picture: \(loose.scales)")

    testContentsOfTheProgram()
}

/// A view that gives its layer an image and the image's scale in place of drawing.
private final class DisplayingView: UIView {
    var image: CGImage?, drawings = 0
    override func draw(_ rect: CGRect) { drawings += 1 }
    override func display(_ layer: CALayer) {
        layer.contents = image
        layer.contentsScale = 2
    }
}

/// An image that a program gives the layer of a view that draws itself: it stays, and its layer's scale places it.
@MainActor private func testContentsOfTheProgram() {
    func picture(_ size: CGFloat, at scale: CGFloat, _ work: () -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        return UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format).image { _ in work() }
    }
    /// The colour at a point of the view, drawn at a scale.
    func pixel(_ view: UIView, _ x: CGFloat, _ y: CGFloat, at scale: CGFloat) -> [UInt8] {
        let image = picture(view.bounds.width, at: scale) { _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true) }
        var bytes = [UInt8](repeating: 0, count: 4)
        guard let whole = image.cgImage, let part = whole.cropping(to: CGRect(x: x * scale, y: y * scale, width: 1, height: 1)),
              let context = CGContext(data: &bytes, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return [] }
        context.draw(part, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return bytes
    }
    let blue: [UInt8] = [0, 0, 255, 255], clear: [UInt8] = [0, 0, 0, 0]
    let image = picture(20, at: 1) {
        UIColor.blue.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: 20, height: 20))
    }.cgImage

    let view = ScaleView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
    view.isOpaque = false
    check(pixel(view, 0, 0, at: 1) == [255, 0, 0, 255] && view.scales == [1], "the view's own drawing")
    view.layer.contents = image
    check(pixel(view, 20, 20, at: 2) == blue && pixel(view, 20, 20, at: 1) == blue && view.scales == [1], "a program's image stays in a finer picture: \(view.scales)")
    view.layer.contentsScale = 2
    view.layer.contentsGravity = .center
    for scale in [1, 2] as [CGFloat] {
        check(pixel(view, 12, 12, at: scale) == clear && pixel(view, 16, 16, at: scale) == blue, "and its layer's scale gives its size, at \(scale)")
    }
    view.setNeedsDisplay()
    _ = pixel(view, 0, 0, at: 1)
    check(view.scales == [1, 2], "the view draws again when it is asked to: \(view.scales)")

    let displaying = DisplayingView(frame: view.bounds)
    displaying.isOpaque = false
    displaying.image = image
    displaying.layer.contentsGravity = .center
    for scale in [1, 2] as [CGFloat] {
        check(pixel(displaying, 12, 12, at: scale) == clear && pixel(displaying, 16, 16, at: scale) == blue && displaying.drawings == 0,
              "an image that displayLayer: sets has its layer's scale, at \(scale)")
    }
}
