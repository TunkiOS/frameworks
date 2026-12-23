import Foundation
import UIKit

// Trait environments: overrides, update passes and change registrations.
// Expectations marked "observed" were read from the system's UIKit on Mac
// Catalyst 27.0 through the same calls, with views in no window.

final class TraitLogView: UIView {
    var log: [String] = []
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        log.append("changed \(previousTraitCollection?.userInterfaceStyle.rawValue ?? -9)->\(traitCollection.userInterfaceStyle.rawValue)")
    }
    @objc func noArguments() { log.append("zero") }
    @objc func oneArgument(_ environment: Any) { log.append("one \((environment as AnyObject) === self)") }
    @objc func twoArguments(_ environment: Any, _ previous: UITraitCollection) { log.append("two \(previous.userInterfaceStyle.rawValue)") }
}

func runTraitEnvironmentTests() {
    testTraitUpdates()
    testTraitOverrides()
    MainActor.assumeIsolated { testTraitRegistrations() }
    testControllerTraits()
    if #available(iOS 26.0, macCatalyst 26.0, *) { testBarTraits() }
    testTraitArchiving()
}

func testTraitUpdates() {
    let screenStyle = UIScreen.main.traitCollection.userInterfaceStyle
    let lone = UIView()
    check(lone.traitCollection.userInterfaceStyle == screenStyle, "a lone view has the screen's traits")
    let root = TraitLogView(frame: .zero), middle = TraitLogView(frame: .zero), leaf = TraitLogView(frame: .zero)
    root.addSubview(middle)
    middle.addSubview(leaf)
    root.overrideUserInterfaceStyle = .dark
    // Observed: the collections stay as they were until an update pass.
    check(root.traitCollection.userInterfaceStyle == screenStyle, "an override waits for an update")
    root.updateTraitsIfNeeded()
    check([root, middle, leaf].allSatisfy { $0.traitCollection.userInterfaceStyle == .dark }, "an update reaches the subviews")
    let expected = "changed \(screenStyle.rawValue)->2"
    check(root.log == [expected] && middle.log == [expected] && leaf.log == [expected], "each view is told once: \(leaf.log)")
    root.updateTraitsIfNeeded()
    check(leaf.log.count == 1, "an update with nothing waiting tells no one")
    let late = TraitLogView(frame: .zero)
    leaf.addSubview(late)
    // Observed: a view added outside a window keeps the screen's traits.
    check(late.traitCollection.userInterfaceStyle == screenStyle, "a view added outside a window waits")
    let other = TraitLogView(frame: .zero)
    other.traitOverrides.horizontalSizeClass = .compact
    other.updateTraitsIfNeeded()
    check(other.traitCollection.horizontalSizeClass == .compact, "a size class override applies")
    check(other.log.count == 1, "any trait change tells the view")
}

func testTraitOverrides() {
    let view = UIView()
    check(view.overrideUserInterfaceStyle == .unspecified, "no style is overridden at first")
    check(!view.traitOverrides.contains(UITraitUserInterfaceStyle.self), "no override at first")
    view.traitOverrides.userInterfaceStyle = .light
    // Observed: the overrides' style and overrideUserInterfaceStyle are one value.
    check(view.overrideUserInterfaceStyle == .light, "the overrides set the override style")
    view.overrideUserInterfaceStyle = .dark
    check(view.traitOverrides.userInterfaceStyle == .dark, "the override style sets the overrides")
    view.overrideUserInterfaceStyle = .unspecified
    check(!view.traitOverrides.contains(UITraitUserInterfaceStyle.self), "unspecified removes the override")
    view.traitOverrides.displayScale = 3
    check(view.traitOverrides.contains(UITraitDisplayScale.self), "an override is kept")
    view.traitOverrides.remove(UITraitDisplayScale.self)
    check(!view.traitOverrides.contains(UITraitDisplayScale.self), "an override is removed")
}

@MainActor func testTraitRegistrations() {
    let view = TraitLogView(frame: .zero)
    var handled: [String] = []
    let registration = view.registerForTraitChanges([UITraitUserInterfaceStyle.self]) { (environment: TraitLogView, previous: UITraitCollection) in
        handled.append("\(previous.userInterfaceStyle.rawValue)->\(environment.traitCollection.userInterfaceStyle.rawValue)")
    }
    view.registerForTraitChanges([UITraitUserInterfaceStyle.self], action: #selector(TraitLogView.noArguments))
    view.registerForTraitChanges([UITraitUserInterfaceStyle.self], action: #selector(TraitLogView.oneArgument(_:)))
    view.registerForTraitChanges([UITraitUserInterfaceStyle.self], action: #selector(TraitLogView.twoArguments(_:_:)))
    view.registerForTraitChanges([UITraitHorizontalSizeClass.self], action: #selector(TraitLogView.noArguments))
    let target = TraitLogView(frame: .zero)
    view.registerForTraitChanges([UITraitUserInterfaceStyle.self], target: target, action: #selector(TraitLogView.noArguments))
    check((registration.copy() as AnyObject) === (registration as AnyObject), "a registration copies as itself")
    check(handled.isEmpty && view.log.isEmpty, "registering calls nothing")
    let screenStyle = UIScreen.main.traitCollection.userInterfaceStyle.rawValue
    view.overrideUserInterfaceStyle = .dark
    view.updateTraitsIfNeeded()
    check(handled == ["\(screenStyle)->2"], "the handler gets the environment and its traits before: \(handled)")
    // Observed: the registrations are called before traitCollectionDidChange.
    check(view.log == ["zero", "one true", "two \(screenStyle)", "changed \(screenStyle)->2"], "actions take up to two arguments: \(view.log)")
    check(target.log == ["zero"], "a target gets its action")
    view.unregisterForTraitChanges(registration)
    view.overrideUserInterfaceStyle = .light
    view.updateTraitsIfNeeded()
    check(handled.count == 1, "an ended registration is not called")
    var colorCalls = 0
    let colors = TraitLogView(frame: .zero)
    colors.registerForTraitChanges(UITraitCollection.systemTraitsAffectingColorAppearance) { (_: TraitLogView, _: UITraitCollection) in colorCalls += 1 }
    colors.traitOverrides.horizontalSizeClass = .compact
    colors.updateTraitsIfNeeded()
    check(colorCalls == 0, "a size class change does not reach color registrations")
    colors.traitOverrides.userInterfaceLevel = .elevated
    colors.updateTraitsIfNeeded()
    check(colorCalls == 1, "a level change reaches color registrations")
}

func testControllerTraits() {
    let controller = UIViewController()
    controller.overrideUserInterfaceStyle = .dark
    // Observed: a controller first asked takes its overrides at once, and so does its view.
    check(controller.traitCollection.userInterfaceStyle == .dark, "a controller's override shows when first asked")
    check(controller.view.traitCollection.userInterfaceStyle == .dark, "the view takes the controller's traits")
    let child = UIViewController()
    controller.addChild(child)
    let compact = UITraitCollection(horizontalSizeClass: .compact)
    controller.setOverrideTraitCollection(compact, forChild: child)
    check(controller.overrideTraitCollection(forChild: child)?.horizontalSizeClass == .compact, "the override for a child is kept")
    check(child.traitCollection.horizontalSizeClass == .compact, "a child takes the override")
    let stranger = UIViewController()
    controller.setOverrideTraitCollection(compact, forChild: stranger)
    // Observed: an override for a controller that is not a child is kept too.
    check(controller.overrideTraitCollection(forChild: stranger)?.horizontalSizeClass == .compact, "an override for any controller is kept")
}

@available(iOS 26.0, macCatalyst 26.0, *)
func testBarTraits() {
    let plain = UITraitCollection()
    // Observed: the later traits default to their first value.
    check(plain.tabAccessoryEnvironment == .unspecified, "no tab accessory environment at first")
    check(plain.splitViewControllerLayoutEnvironment == .none, "no split layout environment at first")
    let inline = UITraitCollection(tabAccessoryEnvironment: .inline)
    check(inline.tabAccessoryEnvironment == .inline, "a collection with a tab accessory environment")
    check(UITraitTabAccessoryEnvironment.identifier == "UITraitTabAccessoryEnvironment", "the trait's identifier")
    check(UITraitTabAccessoryEnvironment.name == "TabAccessoryEnvironment", "the trait's name")
    check(UITraitListEnvironment.identifier == "UITraitListEnvironment", "the list trait's identifier")
    let collapsed = UITraitCollection { $0.splitViewControllerLayoutEnvironment = .collapsed }
    check(collapsed.splitViewControllerLayoutEnvironment == .collapsed, "a collection with a split layout environment")
    check(!UITraitCollection.systemTraitsAffectingColorAppearance.contains { $0.identifier == "UITraitListEnvironment" }, "the list environment is not a color trait")
}

func testTraitArchiving() {
    check(UITraitCollection.supportsSecureCoding, "collections support secure coding")
    let original = UITraitCollection { traits in
        traits.userInterfaceStyle = .dark
        traits.displayScale = 3
        traits.horizontalSizeClass = .compact
        traits.preferredContentSizeCategory = .accessibilityLarge
        traits.sceneCaptureState = .active
        traits.listEnvironment = .sidebar
    }
    guard let data = try? NSKeyedArchiver.archivedData(withRootObject: original, requiringSecureCoding: true),
          let read = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UITraitCollection.self, from: data) else {
        check(false, "a collection archives and reads back")
        return
    }
    check(read == original, "a read collection equals the original")
    // Observed: the keys the system writes.
    var root: [String: Any] = [:]
    if let plist = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
       let objects = plist["$objects"] as? [Any] {
        for case let entry as [String: Any] in objects where entry["UITraitEncodedKeys"] != nil { root = entry }
    }
    check(root["UITraitCollectionBuiltinTrait-_UITraitNameUserInterfaceStyle"] as? Int == 2, "the style is written as a number")
    check(root["UITraitCollectionBuiltinTrait-_UITraitNamePreferredContentSizeCategory"] as? Int == 65537, "the content size is written as its place")
    check(root["UITrait-UITraitSceneCaptureState"] != nil && root["UITrait-UITraitListEnvironment"] != nil, "other traits are written by identifier")
}
