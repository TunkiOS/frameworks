import Foundation
import ObjectiveC

private nonisolated(unsafe) var sceneTraitKey: UInt8 = 0

@objc(UITraitEnvironment) @implementation
extension UIWindowScene {
    /// The values the scene sets for its windows.
    @objc(traitOverrides) var __traitOverrides: any __UITraitOverrides { traitState.overrides }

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

extension UIWindowScene: TraitNode {
    @nonobjc var traitState: TraitState {
        TraitEnvironments.state(of: self, key: &sceneTraitKey) { [weak self] in self }
    }

    /// The screen's traits, which a scene of no session starts from as well.
    @nonobjc var containerTraits: UITraitCollection { UIScreen.main.traitCollection }

    /// Worked out when first asked.
    @nonobjc var startingTraits: UITraitCollection? { nil }

    /// The scene's windows.
    @nonobjc var traitChildren: [any TraitNode] { windows.map { $0 as any TraitNode } }

    /// Tells the scene.
    @nonobjc func traitsChanged(from previous: UITraitCollection) {
        traitCollectionDidChange(previous)
    }

    /// A scene's overrides reach its windows at once, as nothing lays out a scene.
    @nonobjc func traitsNeedUpdate() {
        TraitEnvironments.refresh(self)
    }
}
