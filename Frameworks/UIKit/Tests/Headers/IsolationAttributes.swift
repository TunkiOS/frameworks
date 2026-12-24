// What Swift makes of the isolation, sendability and escaping attributes the
// SDK's headers write: a block declarator on the main actor is a
// `@MainActor @Sendable` function type, a block the SDK marks as not escaping
// is taken without `@escaping`, a method the SDK keeps from having an async
// form has none, and the members of the classes, categories and protocols it
// puts on the main actor are isolated to it, while the constants it marks
// nonisolated are not. Type-checked with -verify against the SDK and against
// this repository's UIKit by Scripts/test-uikit-headers.sh; the diagnostics
// were recorded from the SDK of Mac Catalyst 27.0.
import UIKit

final class Counter { var count = 0 }

@MainActor func blockTypes(_ object: NSObject, collection: any UICollectionViewDropPlaceholderContext,
                           table: any UITableViewDropPlaceholderContext, sidebar: any UITabBarController.Sidebar.Animating,
                           responder: any UIResponderStandardEditActions) {
    // The attribute inside the block's declarator is in the function type.
    let _: Int = object.accessibilityExpandedStatusBlock // expected-error {{cannot convert value of type '(@MainActor @Sendable () -> UIAccessibility.ExpandedStatus)?' to specified type 'Int'}}
    // The one on a block's typedef is not.
    let _: Int = object.accessibilityActivateBlock // expected-error {{cannot convert value of type 'AXBoolReturnBlock?' (aka 'Optional<() -> Bool>') to specified type 'Int'}}
    let plain: () -> UIAccessibility.ExpandedStatus = { .collapsed }
    object.accessibilityExpandedStatusBlock = plain // expected-warning {{converting non-Sendable function value to '@MainActor @Sendable () -> UIAccessibility.ExpandedStatus' may introduce data races}}
    // A closure written in place is on the main actor, where it may use what is not Sendable.
    let counter = Counter()
    object.accessibilityExpandedStatusBlock = { counter.count += 1; return .expanded }

    let _: Int = collection.commitInsertion // expected-error {{cannot convert value of type '@MainActor ((IndexPath) -> Void) -> Bool' to specified type 'Int'}}
    let _: Int = table.commitInsertion // expected-error {{cannot convert value of type '@MainActor ((IndexPath) -> Void) -> Bool' to specified type 'Int'}}
    let _: Int = responder.updateTextAttributes // expected-error {{cannot convert value of type '(@MainActor (([NSAttributedString.Key : Any]) -> [NSAttributedString.Key : Any]) -> Void)?' to specified type 'Int'}}
    let _: Int = sidebar.addAnimations // expected-error {{cannot convert value of type '@MainActor (@escaping () -> Void) -> Void' to specified type 'Int'}}
    let _: Int = sidebar.addCompletion // expected-error {{cannot convert value of type '@MainActor (@escaping () -> Void) -> Void' to specified type 'Int'}}
}

func sidebarCompletionHasNoAsyncForm(_ sidebar: any UITabBarController.Sidebar.Animating) async {
    await sidebar.addCompletion() // expected-error {{missing argument for parameter #1 in call}}
}

func awayFromTheMainActor(_ object: NSObject, item: UITextItem, proposal: UITextDropProposal,
                          sidebar: any UITabBarController.Sidebar.Animating, coordinator: any UIViewControllerTransitionCoordinator,
                          cell: any UIAccessibilityContainerDataTableCell) async {
    _ = object.accessibilityExpandedStatusBlock // expected-warning {{main actor-isolated property 'accessibilityExpandedStatusBlock' cannot be accessed from outside of the actor}}
    _ = object.accessibilityActivateBlock // expected-warning {{main actor-isolated property 'accessibilityActivateBlock' cannot be accessed from outside of the actor}}
    _ = object.accessibilityElements // expected-warning {{main actor-isolated property 'accessibilityElements' cannot be accessed from outside of the actor}}
    _ = object.accessibilityCustomRotors // expected-warning {{main actor-isolated property 'accessibilityCustomRotors' cannot be accessed from outside of the actor}}
    _ = item.range // expected-warning {{main actor-isolated property 'range' cannot be accessed from outside of the actor}}
    _ = proposal.dropAction // expected-warning {{main actor-isolated property 'dropAction' cannot be accessed from outside of the actor}}
    _ = coordinator.isAnimated // expected-warning {{main actor-isolated property 'isAnimated' cannot be accessed from outside of the actor}}
    _ = cell.accessibilityRowRange() // expected-warning {{main actor-isolated instance method 'accessibilityRowRange()' cannot be called from outside of the actor}}
    sidebar.addCompletion { } // expected-warning {{main actor-isolated instance method 'addCompletion' cannot be called from outside of the actor}}

    // String constants of main-actor classes that the SDK marks nonisolated:
    // without the mark each of these lines has a warning like those above.
    _ = UIApplication.openSettingsURLString
    _ = UIResponder.keyboardFrameEndUserInfoKey
    _ = UITextField.didEndEditingReasonUserInfoKey
    // Notification names have none either way, in a class or outside one.
    _ = UIResponder.keyboardWillShowNotification
    _ = UIAccessibility.voiceOverStatusDidChangeNotification
    _ = UIContentSizeCategory.didChangeNotification
}

@available(iOS 26.0, macCatalyst 26.0, *)
func menuConfigurationsAwayFromTheMainActor(_ menu: UIMainMenuSystem.Configuration, find: UIMenuSystem.FindElementGroupConfiguration) async {
    _ = menu.newScenePreference // expected-warning {{main actor-isolated property 'newScenePreference' cannot be accessed from outside of the actor}}
    _ = find.style // expected-warning {{main actor-isolated property 'style' cannot be accessed from outside of the actor}}
}
