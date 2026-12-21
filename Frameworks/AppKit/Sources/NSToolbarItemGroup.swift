#if os(macOS)
import Foundation

private final class ToolbarItemGroupState {
    var subitems: [NSToolbarItem] = []
    var controlRepresentation = NSToolbarItemGroup.ControlRepresentation.automatic
    var selectionMode = NSToolbarItemGroup.SelectionMode.selectOne
    var role = 0
    /// The selected indexes, the most recently selected last.
    var selected: [Int] = []
}

@objc @implementation
extension NSToolbarItemGroup {
    @nonobjc private var group = ToolbarItemGroupState()

    /// An empty group.
    @objc(initWithItemIdentifier:) override init(itemIdentifier: NSToolbarItem.Identifier) {
        super.init(itemIdentifier: itemIdentifier)
    }

    /// The group's items; replacing them clears the selection.
    @objc var subitems: [NSToolbarItem] {
        get { group.subitems }
        set {
            group.subitems = newValue
            group.selected = []
        }
    }

    /// Automatic by default.
    @objc var controlRepresentation: NSToolbarItemGroup.ControlRepresentation {
        get { group.controlRepresentation }
        set { group.controlRepresentation = newValue }
    }

    /// One selected item by default.
    @objc var selectionMode: NSToolbarItemGroup.SelectionMode {
        get { group.selectionMode }
        set { group.selectionMode = newValue }
    }

    /// Automatic by default.
    @available(macOS 27.0, *)
    @objc var role: NSToolbarItemGroup.Role {
        get { NSToolbarItemGroup.Role(rawValue: group.role) ?? .automatic }
        set { group.role = newValue.rawValue }
    }

    /// The most recently selected index still selected, or -1.
    @objc var selectedIndex: Int {
        get { group.selected.last ?? -1 }
        set {
            group.selected = []
            if newValue >= 0 { setSelected(true, at: newValue) }
        }
    }

    /// Selects or deselects an item. Selecting one in a select-one group
    /// deselects the others; a momentary group keeps no selection.
    @objc(setSelected:atIndex:) func setSelected(_ selected: Bool, at index: Int) {
        guard group.subitems.indices.contains(index) else { return }
        group.selected.removeAll { $0 == index }
        guard selected, group.selectionMode != .momentary else { return }
        if group.selectionMode == .selectOne { group.selected = [] }
        group.selected.append(index)
    }

    /// Whether the item at the index is selected.
    @objc(isSelectedAtIndex:) func isSelected(at index: Int) -> Bool { group.selected.contains(index) }
}
#endif
