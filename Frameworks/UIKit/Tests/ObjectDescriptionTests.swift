import Foundation
import QuartzCore
import UIKit

// What objects print for themselves, which programs log and tests of programs compare. Every line was recorded from the
// system's UIKit on Mac Catalyst 27.0, with P for an address.

private func described(_ object: NSObject) -> String {
    object.description.replacingOccurrences(of: "0x[0-9a-f]+", with: "P", options: .regularExpression)
}

@MainActor private func expect(_ object: NSObject, _ text: String, _ what: String) {
    let found = described(object)
    check(found == text, "QUIRK: \(what) is described as \(text) (here: \(found))")
}

@MainActor func runObjectDescriptionTests() {
    testViewDescriptions()
    testGuideDescriptions()
    testImageDescriptions()
    testValueDescriptions()
}

@MainActor private func testViewDescriptions() {
    let view = UIView(frame: CGRect(x: 1, y: 2.5, width: 3, height: 4))
    expect(view, "<UIView: P; frame = (1 2.5; 3 4); layer = <CALayer: P>>", "a view")
    view.alpha = 0.5
    view.isHidden = true
    view.isOpaque = false
    view.clipsToBounds = true
    view.tag = 7
    view.isUserInteractionEnabled = false
    view.autoresizesSubviews = false
    view.autoresizingMask = [.flexibleWidth, .flexibleBottomMargin]
    expect(view, "<UIView: P; frame = (1 2.5; 3 4); clipsToBounds = YES; alpha = 0.5; hidden = YES; opaque = NO; autoresize = W+BM; "
        + "autoresizesSubviews = NO; userInteractionEnabled = NO; tag = 7; layer = <CALayer: P>>", "a view with much set")
    let turned = UIView(frame: CGRect(x: 0, y: 0, width: 2, height: 2))
    turned.addGestureRecognizer(UITapGestureRecognizer())
    turned.transform = CGAffineTransform(scaleX: 2, y: 2)
    expect(turned, "<UIView: P; frame = (-1 -1; 4 4); transform = [2, 0, 0, 2, 0, 0]; gestureRecognizers = <NSArray: P>; layer = <CALayer: P>>", "a transformed view")

    final class Named: UIView {}
    check(described(Named()).contains("Named: P; frame = (0 0; 0 0); layer = <CALayer: P>>"), "a program's class is named")

    let label = UILabel()
    check(!described(label).contains("text ="), "a label without text does not say so")
    label.text = "hello"
    check(described(label).hasPrefix("<UILabel: P; frame = (0 0; 0 0); text = 'h...o' (length = 5); "), "a label's text is cut: \(described(label))")
    label.text = "ab"
    check(described(label).contains("; text = 'ab'; "), "a short one is not")
    check(described(UITextField()).hasPrefix("<UITextField: P; frame = (0 0; 0 0); text = ''; "), "a field always has text: \(described(UITextField()))")
    check(described(UIScrollView()).hasSuffix("; layer = <CALayer: P>; contentOffset: {0, 0}; contentSize: {0, 0}; adjustedContentInset: {0, 0, 0, 0}>"),
          "a scroll view ends with its content: \(described(UIScrollView()))")
    check(described(UITableView()).hasSuffix("adjustedContentInset: {0, 0, 0, 0}; dataSource: (null)>"), "a table with its data source: \(described(UITableView()))")
    let stack = UIStackView()
    check(described(stack).hasSuffix("> axis=horiz distribution=fill alignment=fill NO ARRANGED SUBVIEWS"), "an empty stack says so: \(described(stack))")
    stack.addArrangedSubview(UIView())
    stack.axis = .vertical
    stack.alignment = .center
    check(described(stack).hasSuffix("> axis=vert distribution=fill alignment=center"), "a stack how it arranges: \(described(stack))")
    for (axis, baseline, margins, words) in [(NSLayoutConstraint.Axis.horizontal, true, false, ""), (.horizontal, false, true, " layoutMarginsRelative"),
                                             (.horizontal, true, true, " layoutMarginsRelative"), (.vertical, true, false, " baselineRelative"),
                                             (.vertical, false, true, " layoutMarginsRelative"), (.vertical, true, true, " baselineRelative layoutMarginsRelative")] {
        let stack = UIStackView()
        stack.axis = axis
        stack.isBaselineRelativeArrangement = baseline
        stack.isLayoutMarginsRelativeArrangement = margins
        check(described(stack).hasSuffix(" distribution=fill alignment=fill\(words) NO ARRANGED SUBVIEWS"),
              "QUIRK: a stack says how it spaces, baselines only when vertical: \(described(stack))")
    }
    check(described(UIListContentView(configuration: UIListContentConfiguration.cell())).contains("; layer = <CALayer: P>; configuration = <UIListContentConfiguration: P; "),
          "a list content view its configuration, last")
    check(described(UIVisualEffectView(effect: nil)).hasSuffix("> effect=none"), "an effect view its effect: \(described(UIVisualEffectView(effect: nil)))")
    check(described(UIImageView()).contains("; image = <(null):P (null) anonymous; (0 0)@0>; layer"), "an image view its image: \(described(UIImageView()))")
}

@MainActor private func testGuideDescriptions() {
    expect(UILayoutGuide(), "<UILayoutGuide: P - \"\", layoutFrame = {{0, 0}, {0, 0}}, owningView = (null)>", "a guide")
    let view = UIView(), guide = UILayoutGuide()
    guide.identifier = "id"
    view.addLayoutGuide(guide)
    expect(guide, "<UILayoutGuide: P - \"id\", layoutFrame = {{0, 0}, {0, 0}}, owningView = <UIView: P; frame = (0 0; 0 0); layer = <CALayer: P>>>", "a view's guide")
    expect(UIFocusGuide(), "<UIFocusGuide: P - \"\", layoutFrame = {{0, 0}, {0, 0}}, owningView = (null)>, isEnabled: YES", "a focus guide")
}

@MainActor private func testImageDescriptions() {
    expect(UIImage(), "<UIImage:P anonymous {0, 0} renderingMode=automatic(original)>", "an image with no pixels")
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    let image = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 4), format: format).image { _ in }
    expect(image, "<UIImage:P anonymous {3, 4} renderingMode=automatic(original)>", "a drawn image")
    expect(image.withRenderingMode(.alwaysTemplate), "<UIImage:P anonymous {3, 4} renderingMode=alwaysTemplate>", "a template")
    expect(image.withBaselineOffset(fromBottom: 1).withAlignmentRectInsets(UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4.5)),
           "<UIImage:P anonymous {3, 4} baseline=1,alignmentRectInsets={1, 2, 3, 4.5} renderingMode=automatic(original)>", "an image with places")
    let shown = UIImageView(image: image)
    check(described(shown).contains("; image = <UIImage:P CGImage anonymous; (3 4)@2>; "), "an image view's image: \(described(shown))")

    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("described-\(getpid()).bundle")
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    try? image.pngData()?.write(to: directory.appendingPathComponent("foo@2x.png"))
    if let bundle = Bundle(url: directory), let named = UIImage(named: "foo", in: bundle, compatibleWith: nil) {
        expect(named, "<UIImage:P named(foo) {3, 4} renderingMode=automatic(original)>", "an image found by name")
        check(described(UIImageView(image: named)).contains("; image = <UIImage:P CGImage \"foo\"; (3 4)@2>; "), "in an image view too")
    } else { check(false, "the image is found by name") }

    let sized = image.withConfiguration(UIImage.SymbolConfiguration(pointSize: 20))
    check(described(sized).contains(" anonymous {3, 4} config=<pointSize=20") && described(sized).hasSuffix("> renderingMode=automatic(original)>"),
          "QUIRK: an image that is no symbol shows a symbol's configuration: \(described(sized))")
    expect(image.withConfiguration(UITraitCollection(userInterfaceStyle: .dark).imageConfiguration), "<UIImage:P anonymous {3, 4} renderingMode=automatic(original)>",
           "one with a configuration of traits alone")

    expect(UIImage.SymbolConfiguration.unspecified, "unspecified", "a configuration that sets nothing")
    expect(UIImage.SymbolConfiguration(pointSize: 30, weight: .bold, scale: .large), "pointSize=30, weight=Bold, scale=Large", "a configuration")
    expect(UIImage.SymbolConfiguration(textStyle: .body, scale: .medium), "textStyle=UICTFontTextStyleBody, scale=Medium", "a text style's")
    expect(UIImage.SymbolConfiguration(weight: .ultraLight), "weight=Ultra Light", "a weight's")
    expect(UIImage.SymbolConfiguration(scale: .default), "scale=Default", "the default scale's")
    expect(UIImage.SymbolConfiguration.perform(NSSelectorFromString("configurationPreferringMulticolor"))!.takeUnretainedValue() as! NSObject, "prefers multicolor", "a multicolor one's")
    expect(UIImage.SymbolConfiguration(pointSize: 12.5).withTraitCollection(UITraitCollection(userInterfaceStyle: .light)),
           "pointSize=12.5, traits=(UserInterfaceStyle = Light)", "one with traits")
}

@MainActor private func testValueDescriptions() {
    expect(UISpringTimingParameters(mass: 3, stiffness: 1000, damping: 500, initialVelocity: .zero),
           "<UISpringTimingParameters (P) mass=3.000, stiffness=1000.000, damping=500.000, velocity=(0.000,0.000)>", "a spring")
    expect(UISpringTimingParameters(dampingRatio: 0.5), "<UISpringTimingParameters (P) dampingRatio=0.500, velocity=(0.000,0.000)>", "a spring by its ratio")
    check(described(UIAlertAction(title: "T", style: .default, handler: nil)).contains("Title = \"T\""), "an alert action's title is quoted")
    check(described((UIAlertAction.self as NSObject.Type).init()).contains("Title = \"(null)\""), "so is none")
    let command = (UIKeyCommand.self as NSObject.Type).init()
    check(described(command).hasSuffix("; input: <none>>"), "a key command without a key says so: \(described(command))")

    testInterfaceObjects()

    let attributes = UICollectionViewLayoutAttributes(forCellWith: IndexPath(item: 1, section: 2))
    expect(attributes, "<UICollectionViewLayoutAttributes: P; index path: (2-1); frame = (0 0; 0 0)>", "a cell's attributes")
    attributes.frame = CGRect(x: 1, y: 2, width: 3, height: 4)
    attributes.alpha = 0.5
    attributes.zIndex = 3
    attributes.isHidden = true
    expect(attributes, "<UICollectionViewLayoutAttributes: P; index path: (2-1); frame = (1 2; 3 4); hidden = YES; alpha = 0.5; zIndex = 3>", "attributes with much set")
    expect(UICollectionViewLayoutAttributes(forSupplementaryViewOfKind: "k", with: IndexPath(item: 1, section: 2)),
           "<UICollectionViewLayoutAttributes: P; index path: (2-1); element kind: (k); frame = (0 0; 0 0)>", "a supplementary view's")
}

/// Menus, previews, scenes and the like.
@MainActor private func testInterfaceObjects() {
    let image = UIGraphicsImageRenderer(size: CGSize(width: 3, height: 4)).image { _ in }
    let action = UIAction(title: "b", image: image, identifier: nil) { _ in }
    expect(action, "<UIAction: P; title = b; image = <UIImage: P>>", "an action")
    action.image = nil
    action.attributes = [.disabled, .destructive, .hidden, .keepsMenuPresented]
    action.state = .on
    action.subtitle = "s"
    expect(action, "<UIAction: P; title = b; attributes = (Disabled|Destructive|Hidden|KeepsMenuPresented)>", "an action with attributes")
    if let star = UIImage(systemName: "star") {
        expect(UIAction(title: "", image: star) { _ in }, "<UIAction: P; image = <UIImage: P; symbol = (star)>>", "an action of a symbol")
    }
    expect(UIMenu(title: "q", image: image, identifier: UIMenu.Identifier("i"), options: .displayInline, children: []),
           "<UIMenu: P; title = q; identifier = i; image = <UIImage: P>; options = (Inline); children = <NSArray: P>>", "a menu with an image")

    let curves: [(UIView.AnimationCurve, String)] = [(.easeInOut, "EaseInOut"), (.easeIn, "EaseIn"), (.easeOut, "EaseOut"), (.linear, "linear")]
    for (curve, name) in curves { expect(UICubicTimingParameters(animationCurve: curve), "<UICubicTimingParameters (P) builtin type = \(name)>", "a curve") }
    expect(UICubicTimingParameters(), "<UICubicTimingParameters (P) builtin type = CA Default>", "the curve of parameters made with init")
    expect(UICubicTimingParameters(controlPoint1: CGPoint(x: 0.1, y: 0.2), controlPoint2: CGPoint(x: 0.3, y: 1)),
           "<UICubicTimingParameters (P) timing function = <_UIViewCubicTimingFunction point1 = {0.10000000000000001, 0.20000000000000001} point2 = {0.29999999999999999, 1}>>",
           "a curve of a program's own")

    let swiped = UIContextualAction(style: .destructive, title: nil) { _, _, _ in }
    swiped.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    expect(swiped, "<UIContextualAction: P: style=1, backgroundColor=UIExtendedSRGBColorSpace 1 0 0 1>", "a swipe action")
    swiped.title = "t"
    swiped.image = image
    let line = "<UIContextualAction: P: style=1, title=t, backgroundColor=UIExtendedSRGBColorSpace 1 0 0 1, image=<UIImage:P anonymous {3, 4} renderingMode=automatic(original)>>"
    expect(swiped, line, "one with a title and an image")
    let swipes = UISwipeActionsConfiguration(actions: [swiped])
    swipes.performsFirstActionWithFullSwipe = false
    expect(swipes, "<UISwipeActionsConfiguration: P: actions=(\n    \"\(line)\"\n), performsFirstActionWithFullSwipe=0>", "a row's swipe actions")

    let parameters = UIPreviewParameters()
    parameters.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
    let start = "<UIPreviewParameters: P; backgroundColor = UIExtendedSRGBColorSpace 1 0 0 1", path = UIBezierPath(rect: CGRect(x: 0, y: 0, width: 1, height: 1))
    expect(parameters, start + ">", "a preview's parameters")
    parameters.shadowPath = path
    expect(parameters, start + "; shadowPath = \(described(path))>", "with a shadow")
    parameters.visiblePath = path
    expect(parameters, start + "; visiblePath = \(described(path)); shadowPath = \(described(path))>", "with both paths")
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 10, height: 10)), view = UIView()
    window.addSubview(view)
    expect(UIPreviewTarget(container: view, center: CGPoint(x: 1, y: 2.5)), "<UIPreviewTarget: P; container = <UIView: P>; center = (1 2.5)>", "a preview's target")
    expect(UIPreviewTarget(container: view, center: CGPoint(x: 1, y: 2.5), transform: CGAffineTransform(scaleX: 2, y: 2)),
           "<UIPreviewTarget: P; container = <UIView: P>; center = (1 2.5); transform = [2, 0, 0, 2, 0, 0]>", "one that is scaled")
    expect(UITargetedPreview(view: view), "<UITargetedPreview: P; view = <UIView: P>; parameters = <UIPreviewParameters: P>; target = <UIPreviewTarget: P>>", "a preview")
    expect(UITargetedDragPreview(view: view), "<UITargetedDragPreview: P; view = <UIView: P>; parameters = <UIDragPreviewParameters: P>; target = <UIPreviewTarget: P>>",
           "a drag preview")

    let screen = UIScreen.main, size = screen.bounds.size
    check(described(screen) == "<UIScreen: P; bounds: {{0, 0}, {\(Int(size.width)), \(Int(size.height))}}; mode: \(screen.currentMode.map(described) ?? "")>",
          "the screen is described by its size and mode: \(described(screen))")
    let session = (UISceneSession.self as NSObject.Type).init() as! UISceneSession
    let text = described(session)
    check(text.hasPrefix("<UISceneSession: P; role: UIWindowSceneSessionRoleApplication; persistentIdentifier: \(session.persistentIdentifier); scene: (nil); "
        + "configuration: <UISceneConfiguration: P>; userInfo: <") && text.hasSuffix(": P>>"), "a session by its role, scene and configuration: \(text)")
    expect(UISceneConfiguration(name: "n", sessionRole: .windowApplication), "<UISceneConfiguration: P; name: n>", "a scene configuration")
    expect(UISceneConfiguration(name: nil, sessionRole: .windowApplication), "<UISceneConfiguration: P; name: P>", "one with no name")
}
