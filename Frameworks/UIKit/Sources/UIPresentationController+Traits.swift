import Foundation
import ObjectiveC

private nonisolated(unsafe) var presentationTraitKey: UInt8 = 0

@objc(UITraitEnvironment) @implementation
extension UIPresentationController {
    /// The traits as last brought up to date.
    @objc var traitCollection: UITraitCollection { TraitEnvironments.collection(of: self) }

    /// The values the presentation sets for the presented controller.
    @objc(traitOverrides) var __traitOverrides: any __UITraitOverrides { traitState.overrides }

    /// A plain presentation does nothing.
    @objc(traitCollectionDidChange:) func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {}

    @objc(registerForTraitChanges:withHandler:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withHandler handler: @escaping UITraitChangeHandler) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .handler(handler))
    }

    @objc(registerForTraitChanges:withTarget:action:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withTarget target: Any, action: Selector) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .target(target as AnyObject, action))
    }

    @objc(registerForTraitChanges:withAction:)
    func __registerForTraitChanges(_ traits: [any __UITraitDefinition.Type], withAction action: Selector) -> any UITraitChangeRegistration {
        TraitEnvironments.register(traits, on: self, callback: .selfAction(action))
    }

    @objc(unregisterForTraitChanges:)
    func __unregisterForTraitChanges(_ registration: any UITraitChangeRegistration) {
        TraitEnvironments.unregister(registration, on: self)
    }
}

extension UIPresentationController: TraitNode {
    @nonobjc var traitState: TraitState {
        TraitEnvironments.state(of: self, key: &presentationTraitKey) { [weak self] in self }
    }

    /// The presenting controller's traits with the override collection laid
    /// over them; the main screen's before the presentation starts.
    @nonobjc var containerTraits: UITraitCollection {
        guard let presented else { return UIScreen.main.traitCollection }
        let presenting = presentingViewController
        let base = presenting === presented ? UIScreen.main.traitCollection : presenting.traitCollection
        guard let override = overrideTraitCollection else { return base }
        return UITraitCollection(traitsFrom: [base, override])
    }

    /// Worked out when first asked.
    @nonobjc var startingTraits: UITraitCollection? { nil }

    /// The presented controller.
    @nonobjc var traitChildren: [any TraitNode] { presented.map { [$0] } ?? [] }

    /// Tells the presentation.
    @nonobjc func traitsChanged(from previous: UITraitCollection) {
        traitCollectionDidChange(previous)
    }

    /// Nothing lays out a presentation; its update waits for an explicit pass.
    @nonobjc func traitsNeedUpdate() {}
}
