import Foundation
import UIKitPrivate

// Pop-up buttons and bar items: the menu keeps one of its elements on, and the title follows it.

/// Keeps one element of a menu on and tells of the one that is.
@MainActor
enum PopUpMenus {
    /// Watches `menu` in place of `old`, and turns the first of its elements on when none is.
    ///
    /// QUIRK: the first element of the menu or a menu within it that is on stays on, else the first of them is turned on,
    /// a disabled one too, while a deferred one is passed over; the title follows from then on, also when a program sets a
    /// state, and stays when the menu goes. Observed on Mac Catalyst 27.0 by reading `currentTitle` and the states, pinned
    /// by runMenuPresentationTests.
    static func replace(_ old: inout UIMenu?, with menu: UIMenu?, selected: @escaping (UIMenuElement) -> Void) {
        guard old !== menu else { return }
        if let old { MenuSelectionGroups.unwatch(old) }
        old = menu
        guard let menu else { return }
        MenuSelectionGroups.watch(menu, selected: selected)
        let leaves = MenuLeaves.all(in: menu)
        guard let first = leaves.first(where: { MenuLeaves.state(of: $0) == .on }) ?? leaves.first else { return }
        // Setting the state again tells of an element that is on already.
        MenuLeaves.setState(of: first, to: .on)
    }
}

extension UIButton {
    /// Whether the menu gives the button its title.
    @nonobjc final var isPopUp: Bool { buttonRecord.changesSelection && showsMenuAsPrimaryAction && buttonRecord.menu != nil }

    /// Follows the menu's element that is on, or stops following it, after the menu or what it is for changed.
    @nonobjc final func popUpMenuChanged() {
        PopUpMenus.replace(&buttonRecord.popUpMenu, with: isPopUp ? buttonRecord.menu : nil) { [weak self] element in
            guard let self else { return }
            self.buttonRecord.configuration?.title = element.title
            self.setTitle(element.title, for: .normal)
        }
    }
}

extension UIBarButtonItem {
    /// Follows the menu's element that is on, or stops following it, after the menu or what it is for changed.
    @nonobjc final func popUpMenuChanged() {
        PopUpMenus.replace(&popUpMenu, with: changesSelectionAsPrimaryAction && primaryAction == nil ? menu : nil) { [weak self] element in
            self?.title = element.title
        }
    }
}
