import Foundation
import ObjectiveC
import UIKitPrivate

// Trait environments: views, controllers, presentations and window scenes.
// Each keeps the collection it last brought up to date. A change of its
// overrides, or a move into a window, marks it; an update pass then works
// the collection out again from its container's, lays the overrides over
// it, and tells the environment and whoever registered of what changed,
// then does the same for what it contains.
//
// QUIRK: a collection read after an override changes is the old one until
// `updateTraitsIfNeeded` (or a layout pass in a window) runs. A view starts
// out with the main screen's traits, whatever holds it, until an update
// reaches it (a controller's view, and any controller, takes its container's
// when first asked); an update then tells it of any difference. Observed by
// setting overrides and reading traits before and after an update on Mac
// Catalyst 27.0, pinned by `testTraitUpdates`.

/// One registration: the traits it watches and what it calls.
@objc(_UITraitRegistration)
final class TraitRegistration: NSObject, UITraitChangeRegistration, NSCopying {
    enum Callback {
        case handler(UITraitChangeHandler)
        case target(AnyObject?, Selector)
        case selfAction(Selector)
    }

    let traits: Set<String>
    let callback: Callback
    weak var target: AnyObject?

    init(traits: Set<String>, callback: Callback) {
        self.traits = traits
        self.callback = callback
        if case .target(let object, _) = callback { target = object }
    }

    /// A registration is copied by reference.
    func copy(with zone: NSZone? = nil) -> Any { self }
}

/// An environment's traits, overrides and registrations, in an object of their own.
@MainActor
final class TraitState {
    var cached: UITraitCollection?
    var needsUpdate = false
    let overrides = TraitOverrides(TraitValues())
    var registrations: [TraitRegistration] = []
    /// What a controller lays over this controller's traits, applied while
    /// that controller is the parent.
    var parentOverride: UITraitCollection?
    weak var parentOverrideOwner: AnyObject?
    /// Whether the overrides have ever been set.
    var hasOverrides: Bool { !overrides.values.values.isEmpty || !overrides.defaulted.isEmpty }
}

extension TraitNode {
    /// The override a parent controller set for this one, while it is the parent.
    var appliedParentOverride: UITraitCollection? {
        guard let controller = self as? UIViewController, let owner = traitState.parentOverrideOwner,
              owner === controller.parent else { return nil }
        return traitState.parentOverride
    }
}

/// What the update pass needs from an environment.
@MainActor
protocol TraitNode: AnyObject {
    var traitState: TraitState { get }
    /// The traits of what holds the environment.
    var containerTraits: UITraitCollection { get }
    /// The traits the environment has before its first update, or nil to
    /// work them out when first asked.
    var startingTraits: UITraitCollection? { get }
    /// What the environment holds that takes traits from it.
    var traitChildren: [any TraitNode] { get }
    /// Tells the environment its traits changed.
    func traitsChanged(from previous: UITraitCollection)
    /// Asks the environment for the update pass it needs soon.
    func traitsNeedUpdate()
}

@MainActor
enum TraitEnvironments {
    /// Whether a layout pass that brought traits up to date is under way, so
    /// that the views under it do not do so again.
    static var layingOut = false

    /// The collection an environment shows: the last one brought up to date,
    /// or, the first time, one worked out now.
    static func collection(of node: any TraitNode) -> UITraitCollection {
        if let cached = node.traitState.cached { return cached }
        let made = node.startingTraits ?? compute(node)
        node.traitState.cached = made
        return made
    }

    /// Runs what an environment does for itself with its traits as the current ones. They are not kept, for they may change as it is
    /// put in its place.
    static func asCurrent(for node: any TraitNode, _ work: () -> Void) {
        (node.traitState.cached ?? node.startingTraits ?? compute(node)).performAsCurrent(work)
    }

    /// The container's traits with the environment's own laid over them; the
    /// container's own object when the environment changes nothing. A view's content size limits hold what it
    /// inherits, and not what it overrides itself.
    static func compute(_ node: any TraitNode) -> UITraitCollection {
        let base = node.containerTraits
        let state = node.traitState
        let parentOverride = node.appliedParentOverride
        let limits = (node as? UIView)?.inheritedSizeLimits
        guard parentOverride != nil || state.hasOverrides || limits != nil else { return base }
        var values = base.values
        if let limits, let category = values.object(TraitID.contentSize) as? String {
            values[TraitID.contentSize] = .object(limits.limited(category))
        }
        if let parentOverride { values = values.overlaid(with: parentOverride.values) }
        values = values.overlaid(with: state.overrides.values)
        for key in state.overrides.defaulted { values[key] = nil }
        if values == base.values { return base }
        return UITraitCollection(values: values)
    }

    /// Marks an environment for the next update pass.
    static func invalidate(_ node: any TraitNode) {
        node.traitState.needsUpdate = true
        node.traitsNeedUpdate()
    }

    /// Brings marked environments in and under this one up to date.
    static func updateIfNeeded(_ node: any TraitNode) {
        var seen = Set<ObjectIdentifier>()
        updateIfNeeded(node, seen: &seen)
    }

    private static func updateIfNeeded(_ node: any TraitNode, seen: inout Set<ObjectIdentifier>) {
        guard seen.insert(ObjectIdentifier(node)).inserted else { return }
        if node.traitState.needsUpdate {
            refresh(node, seen: &seen)
        } else {
            for child in node.traitChildren { updateIfNeeded(child, seen: &seen) }
        }
    }

    /// Works out the traits of an environment and everything under it again.
    static func refresh(_ node: any TraitNode) {
        var seen = Set<ObjectIdentifier>()
        refresh(node, seen: &seen)
    }

    private static func refresh(_ node: any TraitNode, seen: inout Set<ObjectIdentifier>) {
        seen.insert(ObjectIdentifier(node))
        let state = node.traitState
        state.needsUpdate = false
        let previous = state.cached ?? node.startingTraits
        let current = compute(node)
        state.cached = current
        if let previous {
            let changed = current.values.changed(from: previous.values)
            if !changed.isEmpty { current.performAsCurrent { deliver(node, previous: previous, changed: changed) } }
        }
        for child in node.traitChildren where !seen.contains(ObjectIdentifier(child)) {
            refresh(child, seen: &seen)
        }
    }

    /// Tells the environment, then each registration watching a changed trait.
    ///
    /// QUIRK: the registrations are called before `traitCollectionDidChange:`;
    /// observed on Mac Catalyst 27.0, pinned by `testTraitRegistrations`.
    static func deliver(_ node: any TraitNode, previous: UITraitCollection, changed: Set<String>) {
        defer { node.traitsChanged(from: previous) }
        let matching = TraitChangeMatching.registrations(node.traitState.registrations.map(\.traits), changed: changed)
        let registrations = node.traitState.registrations
        for index in matching {
            let registration = registrations[index]
            switch registration.callback {
            case .handler(let handler):
                handler(node as! any UITraitEnvironment, previous)
            case .target(_, let action):
                guard let target = registration.target as? NSObject else { continue }
                perform(action, on: target, environment: node, previous: previous)
            case .selfAction(let action):
                guard let object = node as? NSObject else { continue }
                perform(action, on: object, environment: node, previous: previous)
            }
        }
    }

    /// Sends an action that takes nothing, the environment, or the
    /// environment and its previous traits.
    static func perform(_ action: Selector, on receiver: NSObject, environment: any TraitNode, previous: UITraitCollection) {
        switch TraitChangeMatching.argumentCount(of: NSStringFromSelector(action)) {
        case 0: _ = receiver.perform(action)
        case 1: _ = receiver.perform(action, with: environment)
        default: _ = receiver.perform(action, with: environment, with: previous)
        }
    }

    /// Makes a registration over the trait classes.
    static func register(_ traits: [any __UITraitDefinition.Type], on node: any TraitNode,
                         callback: TraitRegistration.Callback) -> TraitRegistration {
        let identifiers = Set(traits.map { TraitClasses.note($0) })
        let registration = TraitRegistration(traits: identifiers, callback: callback)
        node.traitState.registrations.append(registration)
        if node.traitState.cached == nil { node.traitState.cached = compute(node) }
        return registration
    }

    /// Ends a registration; one that is not the environment's is ignored.
    static func unregister(_ registration: any UITraitChangeRegistration, on node: any TraitNode) {
        node.traitState.registrations.removeAll { $0 === registration as AnyObject }
    }

    /// The interface style an environment overrides, or unspecified.
    static func overriddenStyle(of node: any TraitNode) -> UIUserInterfaceStyle {
        guard case .integer(let raw) = node.traitState.overrides.values[TraitID.style] else { return .unspecified }
        return UIUserInterfaceStyle(rawValue: raw) ?? .unspecified
    }

    /// Sets the overridden interface style; unspecified removes it.
    ///
    /// QUIRK: `overrideUserInterfaceStyle` and the overrides' interface style
    /// are one value; observed by setting one and reading the other on Mac
    /// Catalyst 27.0, pinned by `testTraitOverrides`.
    static func setOverriddenStyle(_ style: UIUserInterfaceStyle, of node: any TraitNode) {
        if style == .unspecified {
            node.traitState.overrides.removeTrait(__UITraitUserInterfaceStyle.self)
        } else {
            node.traitState.overrides.userInterfaceStyle = style
        }
    }

    /// The state of an environment, made on first use with its overrides
    /// marking it when they change.
    static func state(of object: AnyObject, key: UnsafeRawPointer, node: @escaping () -> (any TraitNode)?) -> TraitState {
        if let found = objc_getAssociatedObject(object, key) as? TraitState { return found }
        let made = TraitState()
        made.overrides.changed = {
            MainActor.assumeIsolated {
                if let node = node() { invalidate(node) }
            }
        }
        objc_setAssociatedObject(object, key, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }
}
