import Foundation
import UIKit
import UniformTypeIdentifiers

// Drag and drop, pointer, hover, focus, pencil, presses, paste and the other
// interactions, checked against the system's Mac Catalyst UIKit (macOS 27.0).
// Where Catalyst differs from iOS's documented behaviour the test says so.

final class DropRecorder: NSObject, UIDropInteractionDelegate {
    // UIDropProposal belongs to another part of UIKit that is not written
    // yet, so this target proposes nothing, and a drop on it is cancelled.
    var events: [String] = []
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnter session: any UIDropSession) { events.append("enter") }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidExit session: any UIDropSession) { events.append("exit") }
    func dropInteraction(_ interaction: UIDropInteraction, performDrop session: any UIDropSession) { events.append("perform \(session.items.count)") }
    func dropInteraction(_ interaction: UIDropInteraction, concludeDrop session: any UIDropSession) { events.append("conclude") }
    func dropInteraction(_ interaction: UIDropInteraction, sessionDidEnd session: any UIDropSession) { events.append("end") }
}

final class DragSource: NSObject, UIDragInteractionDelegate {
    var events: [String] = []
    func dragInteraction(_ interaction: UIDragInteraction, itemsForBeginning session: any UIDragSession) -> [UIDragItem] {
        events.append("items")
        return [UIDragItem(itemProvider: NSItemProvider(object: "text" as NSString))]
    }
    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, willEndWith operation: UIDropOperation) { events.append("willEnd \(operation.rawValue)") }
    func dragInteraction(_ interaction: UIDragInteraction, session: any UIDragSession, didEndWith operation: UIDropOperation) { events.append("didEnd \(operation.rawValue)") }
}

final class PointerRecorder: NSObject, UIPointerInteractionDelegate {
    var events: [String] = []
    func pointerInteraction(_ interaction: UIPointerInteraction, regionFor request: UIPointerRegionRequest, defaultRegion: UIPointerRegion) -> UIPointerRegion? {
        request.location.x < 50 ? UIPointerRegion(rect: CGRect(x: 0, y: 0, width: 50, height: 50), identifier: "left" as NSString)
            : UIPointerRegion(rect: CGRect(x: 50, y: 0, width: 50, height: 50), identifier: "right" as NSString)
    }
    func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? { .hidden() }
    func pointerInteraction(_ interaction: UIPointerInteraction, willEnter region: UIPointerRegion, animator: any UIPointerInteractionAnimating) {
        events.append("enter \(region.identifier.map { "\($0)" } ?? "")")
    }
    func pointerInteraction(_ interaction: UIPointerInteraction, willExit region: UIPointerRegion, animator: any UIPointerInteractionAnimating) {
        events.append("exit \(region.identifier.map { "\($0)" } ?? "")")
    }
}

/// A boxed rectangle, made the way Foundation encodes CGRect.
func rectValue(_ rect: CGRect) -> NSValue {
    var copy = rect
    return NSValue(bytes: &copy, objCType: "{CGRect={CGPoint=dd}{CGSize=dd}}")
}

final class FocusableView: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override var canBecomeFocused: Bool { true }
}

final class PressRecorder: UIView {
    var began = 0
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) { began += presses.count }
}

final class PencilRecorder: NSObject, UIPencilInteractionDelegate {
    var events: [String] = []
    func pencilInteraction(_ interaction: UIPencilInteraction, didReceiveTap tap: UIPencilInteraction.Tap) { events.append("tap \(tap.timestamp)") }
    func pencilInteraction(_ interaction: UIPencilInteraction, didReceiveSqueeze squeeze: UIPencilInteraction.Squeeze) { events.append("squeeze \(squeeze.phase.rawValue)") }
}

func runInteractionTests() {
    runPreviewTests()
    runDragAndDropTests()
    runPointerAndHoverTests()
    runFocusTests()
    runPressTests()
    runPasteTests()
    runPasteboardProviderTests()
    runOtherInteractionTests()
}

private func runPreviewTests() {
    let parameters = UIPreviewParameters()
    check(parameters.backgroundColor == UIColor.systemBackground, "preview parameters start on the system background")
    parameters.backgroundColor = nil
    check(parameters.backgroundColor == UIColor.systemBackground, "clearing the background brings the system background back")
    let lines = UIPreviewParameters(textLineRects: [rectValue(CGRect(x: 0, y: 0, width: 100, height: 20))])
    check(lines.visiblePath?.bounds == CGRect(x: -14, y: -10, width: 128, height: 40), "text line previews grow each line by 14 and 10 points: \(String(describing: lines.visiblePath?.bounds))")
    check((parameters.copy() as AnyObject) !== parameters, "parameters copy to a new object")

    let superview = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    window.addSubview(superview)
    let view = UIView(frame: CGRect(x: 10, y: 20, width: 100, height: 50))
    superview.addSubview(view)
    let preview = UITargetedPreview(view: view)
    check(preview.target.center == view.center && preview.target.container === superview, "a preview targets the view's centre in its superview")
    check(preview.parameters.backgroundColor == UIColor.clear, "a targeted preview's own parameters are clear")
    check(preview.size == CGSize(width: 100, height: 50), "its size is the view's")
    check((preview.copy() as AnyObject) === preview, "a targeted preview is its own copy")
    check(UITargetedDragPreview(view: view).parameters is UIDragPreviewParameters, "a drag preview's parameters are drag preview parameters")
}

private func runDragAndDropTests() {
    let dropper = DropRecorder()
    let source = DragSource()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let from = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let to = UIView(frame: CGRect(x: 150, y: 150, width: 100, height: 100))
    window.addSubview(from)
    window.addSubview(to)
    window.isHidden = false
    defer { window.isHidden = true }
    let drag = UIDragInteraction(delegate: source)
    drag.isEnabled = true
    from.addInteraction(drag)
    to.addInteraction(UIDropInteraction(delegate: dropper))
    // Enabled by default except on the phone idiom, as Mac Catalyst
    // 27.0 reports; pinned here.
    check(UIDragInteraction.isEnabledByDefault == (UIDevice.current.userInterfaceIdiom != .phone), "drag interactions are on by default off the phone")
    check(!drag.allowsSimultaneousRecognitionDuringLift, "a drag interaction starts without simultaneous lift recognition")
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        check(drag.liftBehavior == .default, "a drag interaction starts with the default lift")
    }

    check(drag._compatBeginDrag(atLocation: CGPoint(x: 50, y: 50)), "a drag begins where the delegate gives items")
    drag._compatMoveDrag(toLocation: CGPoint(x: 200, y: 200))
    drag._compatMoveDrag(toLocation: CGPoint(x: 210, y: 200))
    check(dropper.events == ["enter"], "the drop target hears the session enter once: \(dropper.events)")
    let operation = drag._compatDropDrag()
    check(operation == .cancel, "a target with no proposal cancels the drop")
    check(dropper.events == ["enter", "exit", "end"], "the target hears the session leave and end: \(dropper.events)")
    check(source.events == ["items", "willEnd 0", "didEnd 0"], "the source hears the drag end with the operation: \(source.events)")

    let item = UIDragItem(itemProvider: NSItemProvider())
    check(item.localObject == nil && item.previewProvider == nil, "a drag item starts with no local object or preview")
    check(NSItemProvider().preferredPresentationSize == .zero && NSItemProvider().teamData == nil, "an item provider has no presentation size or team data")

    let spring = UISpringLoadedInteraction { _, _ in }
    check(spring.view == nil, "a spring-loaded interaction is in no view until added")
}

private func runPointerAndHoverTests() {
    let region = UIPointerRegion(rect: CGRect(x: 1, y: 2, width: 3, height: 4), identifier: "a" as NSString)
    check(region.isEqual(UIPointerRegion(rect: CGRect(x: 1, y: 2, width: 3, height: 4), identifier: "a" as NSString)), "regions with the same rectangle and identifier are equal")
    check((region.copy() as AnyObject) !== region && region.latchingAxes == [], "a region copies to a new object and latches on no axis")
    check(region.description.hasSuffix("rect = (1 2; 3 4); identifier = a>"), "a region describes its rectangle and identifier: \(region.description)")
    check(UIPointerStyle.hidden().description.hasSuffix("type = hidden>"), "a hidden style says so")
    check(UIPointerStyle.hidden().accessories.isEmpty, "a style starts with no accessories")

    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
    let recorder = PointerRecorder()
    let pointer = UIPointerInteraction(delegate: recorder)
    view.addInteraction(pointer)
    check(pointer.isEnabled && pointer.view === view, "a pointer interaction is on and knows its view")
    pointer._compatPointerMoved(toLocation: CGPoint(x: 10, y: 10), modifiers: [])
    pointer._compatPointerMoved(toLocation: CGPoint(x: 20, y: 10), modifiers: [])
    pointer._compatPointerMoved(toLocation: CGPoint(x: 70, y: 10), modifiers: [])
    pointer._compatPointerExited()
    check(recorder.events == ["enter left", "exit left", "enter right", "exit right"], "the pointer enters and leaves regions: \(recorder.events)")
    let lockController = UIViewController()
    lockController.setNeedsUpdateOfPrefersPointerLocked()
    check(!lockController.prefersPointerLocked && lockController.childViewControllerForPointerLock == nil, "a controller asks for no pointer lock and names no child")
    check(UIPointerShape.defaultCornerRadius == .leastNormalMagnitude, "the default corner radius asks for the system's")
    check(UIPointerAccessory.Position.defaultOffset == 16 && UIPointerAccessory.Position.top.offset == 14, "accessories sit 16 points out by default, 14 at the named positions")
    check(UIPointerAccessory.Position.bottomLeft.angle == .pi * 5 / 4, "the named positions go clockwise from the top")
    let arrow = UIPointerAccessory.arrow(.top)
    check(arrow.orientationMatchesAngle, "an arrow turns to its angle")
    if case .roundedRect(let rect, _) = UIPointerShape._unconditionallyBridgeFromObjectiveC(UIPointerShape.roundedRect(CGRect(x: 0, y: 0, width: 4, height: 4))._bridgeToObjectiveC()) {
        check(rect.width == 4, "a rounded rectangle shape bridges both ways")
    } else {
        check(false, "a rounded rectangle shape bridges both ways")
    }
    check(UIPointerStyle(shape: .verticalBeam(length: 10)).description.hasSuffix("type = shape>"), "a shape style says so")
    check(region.identifier == AnyHashable("a" as NSString), "a region gives its identifier back")

    let style = UIHoverStyle.__automatic()
    check(style.isEnabled && style.shape == nil, "the automatic hover style is on, with no shape")
    check(view.hoverStyle == nil, "a view has no hover style at first")
    view.hoverStyle = style
    check(view.hoverStyle !== style && view.hoverStyle == style, "a view keeps an equal copy of its hover style")

    let hover = UIHoverGestureRecognizer()
    check(hover.zOffset == 0 && hover.altitudeAngle == 0 && hover.azimuthAngle(in: nil) == 0, "a pointer hovers with no pencil values")
    check(hover.azimuthUnitVector(in: nil) == CGVector(dx: 0, dy: 0) && hover.rollAngle == 0, "a pointer hovers with no azimuth direction or roll")
    view.addGestureRecognizer(hover)
    hover._compatHover(atLocation: CGPoint(x: 5, y: 5))
    check(hover.state == .began, "hovering begins the recognizer")
    hover._compatHoverEnded()
    check(hover.state == .ended || hover.state == .possible, "leaving the view ends it")
}

private func runFocusTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let controller = UIViewController()
    window.rootViewController = controller
    let sub = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    let far = UIView(frame: CGRect(x: 100, y: 100, width: 10, height: 10))
    controller.view.addSubview(sub)
    controller.view.addSubview(far)

    check(!sub.canBecomeFocused && !sub.isFocused && sub.focusGroupIdentifier == nil, "a plain view cannot be focused and has no group")
    check(sub.parentFocusEnvironment === controller.view, "a view's parent environment is its superview")
    check(controller.view.parentFocusEnvironment === controller, "a root view's parent environment is its controller")
    check(controller.preferredFocusEnvironments.first === controller.view, "a controller prefers its view")
    check(controller.restoresFocusAfterTransition, "a controller restores focus after transitions (system, in a program with an application)")
    check(sub.preferredFocusEnvironments.isEmpty && sub.focusItemContainer === sub, "a view prefers nothing and holds its own items")
    check(sub.coordinateSpace === sub, "a view is its own coordinate space")
    // Mac Catalyst 27.0 gives every subview here; iOS documents the items in the rectangle.
    let items = controller.view.focusItems(in: CGRect(x: 0, y: 0, width: 20, height: 20))
    check(items.count == 1 && items.first === sub, "the items are the subviews in the rectangle")
    check(sub.focusEffect != nil && sub.focusEffect !== sub.focusEffect, "a view with no focus effect gives a new plain one each time")
    check(sub.isTransparentFocusItem && FocusableView(frame: .zero).isTransparentFocusItem, "views are transparent focus items")
    check(UIFocusSystem.__environment(controller, contains: sub), "a controller contains its view's subviews")
    check(!UIFocusSystem.__environment(sub, contains: controller), "a subview does not contain its controller")
    check(UIFocusSystem.focusSystem(for: UIView()) == nil, "a view in no window scene has no focus system")

    let guide = UIFocusGuide()
    check(guide.isEnabled && guide.preferredFocusEnvironments.isEmpty, "a focus guide is on and prefers nothing")
    guide.preferredFocusEnvironments = [sub]
    guide.preferredFocusEnvironments = nil
    check(guide.preferredFocusEnvironments.isEmpty, "clearing a guide's environments empties them")
    guide.preferredFocusedView = sub
    check(guide.preferredFocusEnvironments.count == 1, "a preferred view becomes the guide's environment")

    let halo = UIFocusHaloEffect.effect(rect: CGRect(x: 1, y: 2, width: 3, height: 4))
    check(halo.position == .automatic && halo.containerView == nil, "a halo sits automatically, in no container")
    check((halo.copy() as AnyObject) === halo, "a halo is its own copy")
    check(halo.isEqual(UIFocusHaloEffect.effect(rect: CGRect(x: 1, y: 2, width: 3, height: 4))), "halos of the same rectangle are equal")
    check(!halo.isEqual(UIFocusHaloEffect.effect(rect: CGRect(x: 1, y: 2, width: 3, height: 5))), "halos of other rectangles are not")
    check(!UIFocusEffect.effect().isEqual(UIFocusEffect.effect()), "plain effects are equal only to themselves")

    let coordinator = UIFocusAnimationCoordinator()
    var ran: [String] = []
    coordinator.addCoordinatedAnimations({ ran.append("a") }, completion: { ran.append("c") })
    check(ran.isEmpty, "coordinated animations wait for a focus move")
    coordinator._compatRunAnimations(withDuration: 0.25)
    check(ran == ["a", "c"], "a move runs them, then their completions")
    check(UIFocusDebugger.status().description.contains("no item holds focus"), "the debugger says nothing holds focus")
}

private func runPressTests() {
    let key = UIKey(compatKeyCode: .keyboardA, characters: "a", charactersIgnoringModifiers: "a", modifierFlags: [.command])
    check(key.keyCode == .keyboardA && key.characters == "a" && key.modifierFlags == .command, "a key keeps its values")
    check((key.copy() as! UIKey).isEqual(key), "a copy of a key is equal to it")
    let data = try? NSKeyedArchiver.archivedData(withRootObject: key, requiringSecureCoding: false)
    let back = data.flatMap { try? NSKeyedUnarchiver.unarchiveTopLevelObjectWithData($0) } as? UIKey
    check(back?.isEqual(key) == true, "a key reads back from an archive")
    check(UIKey().characters.isEmpty && UIKey().modifierFlags == [], "an empty key has no text")

    let press = UIPress()
    check(press.key == nil && press.phase == .began && press.force == 0 && press.window == nil, "an empty press has nothing in it")
    let parent = PressRecorder(frame: .zero)
    let child = UIView()
    parent.addSubview(child)
    let keyPress = UIPress(compatKey: key, type: .select, phase: .began, timestamp: 1, responder: child, window: nil)
    let event = UIPressesEvent._compatEvent(withPresses: [keyPress], timestamp: 1)
    check(event.type == .presses && event.allPresses.count == 1, "a presses event holds its presses")
    child.pressesBegan([keyPress], with: event)
    check(parent.began == 1, "a responder passes presses on to the next responder")
}

private func runPasteTests() {
    let configuration = UIPasteConfiguration()
    check(configuration.acceptableTypeIdentifiers.isEmpty, "a paste configuration takes nothing at first")
    configuration.addAcceptableTypeIdentifiers(["public.png", "public.jpeg", "public.png"])
    check(configuration.acceptableTypeIdentifiers == ["public.png", "public.jpeg"], "types are kept in order without repeats")
    let strings = UIPasteConfiguration(typeIdentifiersForAcceptingClass: NSString.self)
    check(strings.acceptableTypeIdentifiers.contains(UTType.plainText.identifier), "a string configuration takes plain text")
    check(UIPasteConfiguration(typeIdentifiersForAcceptingClass: NSURL.self).acceptableTypeIdentifiers.contains(UTType.url.identifier), "a URL configuration takes URLs")
    let copy = configuration.copy() as! UIPasteConfiguration
    check(copy !== configuration && copy.isEqual(configuration), "a copy is a new, equal configuration")
    let archived = try? NSKeyedArchiver.archivedData(withRootObject: configuration, requiringSecureCoding: true)
    let unarchived = archived.flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIPasteConfiguration.self, from: $0) }
    check(unarchived?.isEqual(configuration) == true, "a configuration reads back with secure coding")
    check(UIView().pasteConfiguration == nil && UIResponder().pasteConfiguration == nil, "responders take nothing at first")

    let control = UIPasteControl(configuration: UIPasteControl.Configuration())
    check(control.configuration.displayMode == .iconAndLabel && control.configuration.cornerRadius == 0, "a paste control has the default look")
    check(control.target == nil && control.intrinsicContentSize == .zero, "it has no target and takes no room")
    check(control.configuration !== control.configuration, "it gives a new copy of its look each time")
    let archiver = NSKeyedArchiver(requiringSecureCoding: true)
    configuration.encode(with: archiver)
    archiver.finishEncoding()
    let reader = try? NSKeyedUnarchiver(forReadingFrom: archiver.encodedData)
    reader?.requiresSecureCoding = false
    check(reader?.decodeObject(forKey: "at") is NSOrderedSet, "the types are archived under \"at\" as an ordered set")
}

private func runOtherInteractionTests() {
    let tip = UIToolTipInteraction(defaultToolTip: "Tip")
    check(tip.isEnabled && tip.defaultToolTip == "Tip" && tip.delegate == nil, "a tool tip interaction keeps its tip")
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    view.addInteraction(tip)
    check(view.gestureRecognizers?.isEmpty ?? true, "a tool tip interaction adds no recognizers")
    check(tip._compatConfiguration(at: CGPoint(x: 5, y: 5))?.toolTip == "Tip", "the default tip is given inside the view")
    check(UIToolTipConfiguration.configuration(toolTip: "x").sourceRect == nil, "a tip for the whole view has no area")

    var bands: [CGRect] = []
    let band = UIBandSelectionInteraction { bands.append($0.selectionRect ?? .null) }
    check(band.isEnabled && band.state == .possible && band.selectionRect == nil, "a band selection starts with no band")
    view.addInteraction(band)
    check(band._compatBegin(at: CGPoint(x: 10, y: 10), modifierFlags: .shift), "a band begins")
    band._compatMove(to: CGPoint(x: 4, y: 30))
    band._compatEnd()
    check(bands.last == CGRect(x: 4, y: 10, width: 6, height: 20) && band.initialModifierFlags == .shift, "the band spans the drag: \(bands)")

    // Large content viewing is off, as on Mac Catalyst 27.0.
    check(!UILargeContentViewerInteraction.isEnabled, "large content viewing is off")
    check(!view.showsLargeContentViewer && view.largeContentTitle == nil, "a view shows no large content at first")

    // The pencil preferences Mac Catalyst 27.0 reports.
    check(UIPencilInteraction.preferredTapAction == .switchEraser && UIPencilInteraction.preferredSqueezeAction == .showContextualPalette, "pencil actions are the system's defaults")
    check(!UIPencilInteraction.prefersPencilOnlyDrawing && UIPencilInteraction.prefersHoverToolPreview, "pencil drawing is not pencil-only")
    let pencilRecorder = PencilRecorder()
    let pencil = UIPencilInteraction(delegate: pencilRecorder)
    pencil._compatTap(atTimestamp: 2, hoverPose: nil)
    pencil._compatSqueeze(with: .ended, timestamp: 3, hoverPose: nil)
    check(pencilRecorder.events == ["tap 2.0", "squeeze 2"], "the delegate hears taps and squeezes: \(pencilRecorder.events)")
    check(!UIScribbleInteraction.isPencilInputExpected, "no pencil input is expected")

    if #available(iOS 27.1, macCatalyst 27.1, *) {
        var hinges: [UIHinge.Status] = []
        let hinge = UIHingeInteraction { _, update in hinges.append(update.hinge?.status ?? .unknown) }
        view.addInteraction(hinge)
        hinge._compatHingeDidChange(UIHinge(compatStatus: .partiallyOpen, angle: 90))
        check(hinges == [.partiallyOpen], "a hinge interaction hears hinge changes")
    }

    if #available(iOS 26.0, macCatalyst 26.0, *) {
        let edge = UIScrollEdgeElementContainerInteraction()
        check(edge.edge == [] && edge.scrollView == nil, "a scroll edge container starts with no edge or scroll view")
    }
}

/// Waits on the main run loop until the condition holds or a second passes.
private func spin(until condition: () -> Bool) {
    let end = Date().addingTimeInterval(1)
    while !condition() && Date() < end { RunLoop.main.run(until: Date().addingTimeInterval(0.01)) }
}

private func runPasteboardProviderTests() {
    let board = UIPasteboard.withUniqueName()
    defer { UIPasteboard.remove(withName: board.name) }
    board.setPersistent(false)
    check(board.isPersistent, "setting persistence is ignored")

    board.setObjects(["one" as NSString, "two" as NSString])
    check(board.numberOfItems == 2 && board.strings == ["one", "two"], "objects become one item each: \(board.items)")
    let providers = board.itemProviders
    check(providers.count == 2 && providers[0].hasItemConformingToTypeIdentifier("public.utf8-plain-text"), "each item comes back as a provider of its types")

    let custom = NSItemProvider()
    custom.registerDataRepresentation(forTypeIdentifier: "com.example.x", visibility: .all) { completion in
        completion(Data([1, 2]), nil)
        return nil
    }
    let count = board.changeCount
    board.itemProviders = [custom]
    check(board.changeCount == count + 1 && board.types == ["com.example.x"] && board.data(forPasteboardType: "com.example.x") == Data([1, 2]),
          "a provider's data becomes an item")

    board.setItemProviders([NSItemProvider(object: "soon" as NSString)], localOnly: true, expirationDate: Date().addingTimeInterval(0.1))
    check(board.string == "soon", "items are there until they expire")
    spin { board.numberOfItems == 0 }
    check(board.numberOfItems == 0, "expired items are taken away")

    var patterns: Set<UIPasteboard.DetectionPattern>?
    board.string = "42"
    board.__detectPatterns(forPatterns: [.number, .probableWebURL, .probableWebSearch]) { found, _ in patterns = found }
    check(patterns == nil, "detection answers later")
    spin { patterns != nil }
    check(patterns == [.number], "a number is a number and nothing else: \(String(describing: patterns))")

    var values: [UIPasteboard.DetectionPattern: Any]?
    board.__detectValues(forPatterns: [.number]) { found, _ in values = found }
    spin { values != nil }
    check((values?[.number] as? NSNumber)?.doubleValue == 42, "a number's value is the number")

    var perItem: [Set<UIPasteboard.DetectionPattern>]?
    board.strings = ["example.com", "hello world", "write to a@example.com"]
    let email = UIPasteboard.DetectionPattern(rawValue: "com.apple.uikit.pasteboard-detection-pattern.dd.email")
    board.__detectPatterns(forPatterns: [.probableWebURL, .probableWebSearch, email], inItemSet: IndexSet([0, 1, 2, 9])) { found, _ in perItem = found }
    spin { perItem != nil }
    check(perItem == [[.probableWebURL], [.probableWebSearch], [.probableWebSearch, email]],
          "each chosen item is judged on its own, and indexes past the end are left out: \(String(describing: perItem))")
}
