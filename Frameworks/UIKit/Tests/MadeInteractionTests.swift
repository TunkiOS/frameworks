import Foundation
import UIKit

// Interactions and the objects handed about with them, made with a plain `init`: what they hold, and what they do in a view.
// Every value was read from the same objects of the system's UIKit on Mac Catalyst 27.0.

/// A program's own interaction that sets itself up in `init`.
private final class CountingDrop: UIDropInteraction {
    var setUps = 0
    @objc dynamic func setUp() { setUps += 1 }
    override init(delegate: any UIDropInteractionDelegate) { super.init(delegate: delegate); setUp() }
}
private final class CountingPointer: UIPointerInteraction {
    var setUps = 0
    override init(delegate: (any UIPointerInteractionDelegate)?) { super.init(delegate: delegate); setUps += 1 }
}
private final class Host: UIView, UIDropInteractionDelegate, UIEditMenuInteractionDelegate {}

private func isNil(_ object: NSObject, _ keys: String...) -> Bool { keys.allSatisfy { object.value(forKey: $0) == nil } }

@MainActor func runMadeInteractionTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.isHidden = false
    defer { window.isHidden = true }
    let host = Host(frame: CGRect(x: 10, y: 10, width: 100, height: 40))
    window.addSubview(host)

    // Each is added to a view in a window, and taken out.
    let interactions: [NSObject.Type] = [
        UIBandSelectionInteraction.self, UIContextMenuInteraction.self, UIDragInteraction.self, UIDropInteraction.self, UIEditMenuInteraction.self,
        UIFindInteraction.self, UIScribbleInteraction.self, UILargeContentViewerInteraction.self,
        UIPointerInteraction.self, UISpringLoadedInteraction.self, UITextInteraction.self, UITextSelectionDisplayInteraction.self,
    ] + [NSClassFromString("UIIndirectScribbleInteraction") as! NSObject.Type]
    for type in interactions {
        let interaction = type.init() as! NSObject & UIInteraction
        check(type.instancesRespond(to: NSSelectorFromString("delegate")) ? isNil(interaction, "delegate") : true, "\(type) made with init has no delegate")
        host.addInteraction(interaction)
        check(interaction.view === host && host.interactions.contains { $0 === interaction }, "\(type) made with init goes in a view")
        host.removeInteraction(interaction)
        check(!host.interactions.contains { $0 === interaction }, "and out of it")
    }

    let band = plainlyMade(UIBandSelectionInteraction.self)
    check(!band.isEnabled && band.state == .possible && band.selectionRect == nil && band.initialModifierFlags == [], "a band selection of no handler is off")
    check(UIBandSelectionInteraction { _ in }.isEnabled, "one with a handler is on")
    check(plainlyMade(UIPointerInteraction.self).isEnabled, "a pointer interaction is on")
    check(plainlyMade(UIDragInteraction.self).isEnabled == UIDragInteraction.isEnabledByDefault, "a drag interaction is on where it is by default")

    // A subclass's designated initializer is reached once.
    check(plainlyMade(CountingPointer.self).setUps == 1, "init calls the initializer a subclass overrides, once")
    check(CountingDrop(delegate: host).setUps == 1, "and a subclass's own initializer sets up once")

    let edit = plainlyMade(UIEditMenuInteraction.self)
    host.addInteraction(edit)
    check(edit.location(in: host).x == .greatestFiniteMagnitude, "an edit menu interaction shows nothing at first")
    edit.dismissMenu()
    host.removeInteraction(edit)
    let menu = plainlyMade(UIEditMenuConfiguration.self)
    check(isNil(menu, "identifier") && menu.sourcePoint == .zero && menu.preferredArrowDirection == .automatic, "an edit menu configuration is of the origin, with no identifier")
    check(menu.description.hasSuffix("identifier=(null), sourcePoint={0, 0}, arrowDirection=.automatic>"), "and says so: \(menu.description)")

    let find = plainlyMade(UIFindInteraction.self)
    host.addInteraction(find)
    find.presentFindNavigator(showingReplace: false)
    check(!find.isFindNavigatorVisible && find.activeFindSession == nil && find.searchText == nil, "a find interaction with no delegate begins no session")
    host.removeInteraction(find)
    let session = plainlyMade(UITextSearchingFindSession.self)
    session.performSearch(query: "a", options: nil)
    session.highlightNextResult(in: .forward)
    check(session.searchableObject == nil && session.resultCount == 0 && session.highlightedResultIndex == NSNotFound && !session.supportsReplacement,
          "a session over nothing finds nothing")

    let spring = plainlyMade(UISpringLoadedInteraction.self)
    check(isNil(spring, "interactionBehavior", "interactionEffect"), "a spring-loaded interaction has no behavior or effect")

    // Text.
    let text = plainlyMade(UITextInteraction.self)
    check(text.textInteractionMode.rawValue == -1 && text.textInput == nil && text.gesturesForFailureRequirements.isEmpty, "a text interaction of no mode has the mode -1")
    let display = plainlyMade(UITextSelectionDisplayInteraction.self)
    check(!display.isActivated && display.textInput == nil && display.cursorView is UIStandardTextCursorView && display.handleViews.count == 2,
          "a selection display of no text is not activated, and has a cursor and two handles")
    display.isActivated = true
    display.layoutManagedSubviews()
    check(display.isActivated, "it can be activated")
    let animator = plainlyMade(UITextCursorDropPositionAnimator.self)
    var ran = 0
    animator.setCursorVisible(true, animated: false)
    animator.placeCursor(at: UITextPosition(), animated: false)
    animator.animate(alongsideChanges: { ran += 1 }, completion: { ran += 1 })
    check(isNil(animator, "cursorView", "textInput") && ran == 0, "a drop position animator of no cursor does nothing")
    check(plainlyMade(UITextFormattingCoordinator.self).delegate == nil, "a formatting coordinator of no scene")
    let tokenizer = plainlyMade(UITextInputStringTokenizer.self)
    check(tokenizer.rangeEnclosingPosition(UITextPosition(), with: .word, inDirection: .storage(.forward)) == nil
          && !tokenizer.isPosition(UITextPosition(), atBoundary: .word, inDirection: .storage(.forward)), "a tokenizer of no text finds nothing")

    let rules = plainlyMade(UITextInputPasswordRules.self)
    check(isNil(rules, "passwordRulesDescriptor") && !rules.isEqual(UITextInputPasswordRules(descriptor: "")) && !rules.description.contains(";"), "password rules of no descriptor")
    check(isNil(rules.copy() as! NSObject, "passwordRulesDescriptor") && rules.isEqual(rules.copy()), "and their copy")
    let archived = try! NSKeyedArchiver.archivedData(withRootObject: rules, requiringSecureCoding: true)
    let read = try! NSKeyedUnarchiver.unarchivedObject(ofClass: UITextInputPasswordRules.self, from: archived)!
    check(isNil(read, "passwordRulesDescriptor") && read.isEqual(rules), "and what is read back from their archive")

    if #available(iOS 18.2, macCatalyst 18.2, *) {
        let writing = plainlyMade(UIWritingToolsCoordinator.self)
        check(writing.delegate == nil && writing.state == .inactive && writing.description.hasSuffix("> view=0x0 delegate=0x0 state=None"), "a Writing Tools coordinator: \(writing.description)")
        host.addInteraction(writing)
        check(writing.view === host && writing.effectContainerView === host, "goes in a view")
        host.removeInteraction(writing)
        let context = plainlyMade(UIWritingToolsCoordinator.Context.self)
        check(isNil(context, "attributedString", "identifier") && context.range == NSRange(location: 0, length: 0) && context.resolvedRange == NSRange(location: 0, length: 0),
              "a Writing Tools context of no text")
        check(context.description.hasSuffix("> range={0,0} text=(null)"), "says so")
        let made = UIWritingToolsCoordinator.Context(attributedString: NSAttributedString(string: "abc"), range: NSRange(location: 1, length: 1))
        check(made.description.hasSuffix("> range={1,1} no resolved range, text=abc"), "and one with text gives it: \(made.description)")
    }

    // Dragging.
    let item = plainlyMade(UIDragItem.self)
    item.localObject = "x"
    check(isNil(item, "itemProvider", "previewProvider") && item.localObject as? String == "x", "a drag item of no data keeps its local object")
    let preview = plainlyMade(UIDragPreview.self)
    check(isNil(preview, "view", "parameters") && isNil(preview.copy() as! NSObject, "view", "parameters") && preview.copy() as AnyObject !== preview, "a drag preview of no view, and its copy")
    let tip = plainlyMade(UIToolTipConfiguration.self)
    check(isNil(tip, "toolTip") && (tip.value(forKey: "sourceRect") as? CGRect) == .zero, "a tool tip configuration of no tip")

    // Haptics.
    let impact = UIImpactFeedbackGenerator()
    check(impact.description.hasSuffix(": style=Light>"), "an impact generator is light at first: \(impact.description)")
    let names: [(UIImpactFeedbackGenerator.FeedbackStyle, String)] = [(.medium, "Medium"), (.heavy, "Heavy"), (.soft, "Unknown"), (.rigid, "Unknown")]
    for (style, name) in names { check(UIImpactFeedbackGenerator(style: style).description.hasSuffix(": style=\(name)>"), "the style is described as \(name)") }
    impact.prepare()
    impact.impactOccurred()

    runMadeUpdateLinkTests(host)
}

// The SDK leaves update links and preview interactions out of Mac Catalyst, so they are reached by name.
@MainActor private func runMadeUpdateLinkTests(_ host: UIView) {
    func made(_ name: String) -> NSObject { (NSClassFromString(name) as! NSObject.Type).init() }
    let info = made("UIUpdateInfo")
    for key in ["modelTime", "completionDeadlineTime", "estimatedPresentationTime"] { check(info.value(forKey: key) as? Double == 0, "information of no update has the \(key) 0") }
    let link = made("UIUpdateLink")
    check(link.value(forKey: "enabled") as? Bool == false, "a link of no view is off")
    var ran = 0
    let handler: @convention(block) (AnyObject, AnyObject) -> Void = { _, _ in ran += 1 }
    let phase = NSClassFromString("UIUpdateActionPhase")!.value(forKey: "beforeCADisplayLinkDispatch") as! NSObject
    link.perform(NSSelectorFromString("addActionToPhase:handler:"), with: phase, with: handler)
    link.setValue(true, forKey: "enabled")
    // A link with a view runs what is added to its phases, and never what is added to a phase of the program's own making.
    let factory = NSClassFromString("UIUpdateLink") as! NSObject.Type
    let viewed = factory.perform(NSSelectorFromString("updateLinkForView:"), with: host)!.takeUnretainedValue() as! NSObject
    var phases: [String] = []
    let known: @convention(block) (AnyObject, AnyObject) -> Void = { _, _ in phases.append("known") }
    let own: @convention(block) (AnyObject, AnyObject) -> Void = { _, _ in phases.append("own") }
    viewed.perform(NSSelectorFromString("addActionToPhase:handler:"), with: made("UIUpdateActionPhase"), with: own)
    viewed.perform(NSSelectorFromString("addActionToPhase:handler:"), with: phase, with: known)
    viewed.setValue(true, forKey: "enabled")
    let limit = Date(timeIntervalSinceNow: 5)
    while phases.isEmpty, limit.timeIntervalSinceNow > 0 { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.05)) }
    viewed.setValue(false, forKey: "enabled")
    link.setValue(false, forKey: "enabled")
    check(ran == 0, "a link of no view runs nothing")
    check(phases.contains("known") && !phases.contains("own"), "a phase made with init is none of an update's")
    let press = made("UIPreviewInteraction")
    check(press.value(forKey: "view") == nil && press.value(forKey: "delegate") == nil, "a preview interaction over no view")
}
