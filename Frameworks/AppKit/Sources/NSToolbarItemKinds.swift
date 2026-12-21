#if os(macOS)
import Foundation

@objc @implementation
extension NSMenuToolbarItem {
    @nonobjc private var itemMenu = NSMenu()
    @nonobjc private var indicator = true

    /// The menu shown; an empty one until another is given.
    @objc var menu: NSMenu {
        get { itemMenu }
        set { itemMenu = newValue }
    }

    /// Shown by default.
    @objc var showsIndicator: Bool {
        get { indicator }
        set { indicator = newValue }
    }
}

@objc @implementation
extension NSSearchToolbarItem {
    @nonobjc private var field: NSSearchField?
    @nonobjc private var resignsOnCancel = true
    // QUIRK: the preferred width starts at 240 points (macOS 27.0.1, reading
    // preferredWidthForSearchField of a new item). Pinned by runToolbarItemKindTests.
    @nonobjc private var preferredWidth: CGFloat = 240

    /// The field, made the first time it is asked for, and shown as the item's view.
    @objc var searchField: NSSearchField {
        get {
            if let field { return field }
            let made = NSSearchField(frame: NSRect(x: 0, y: 0, width: preferredWidth, height: 22))
            field = made
            view = made
            return made
        }
        set {
            field = newValue
            view = newValue
        }
    }

    /// On by default.
    @objc var resignsFirstResponderWithCancel: Bool {
        get { resignsOnCancel }
        set { resignsOnCancel = newValue }
    }

    /// The width the field would like; 240 until another is given.
    @objc var preferredWidthForSearchField: CGFloat {
        get { preferredWidth }
        set {
            preferredWidth = newValue
            maxSize = NSSize(width: newValue, height: maxSize.height)
        }
    }

    /// Makes the field its window's first responder.
    @objc func beginSearchInteraction() {
        let field = searchField
        field.window?.makeFirstResponder(field)
    }

    /// Nothing to undo: the field keeps what was typed.
    @objc func endSearchInteraction() {}
}

@objc @implementation
extension NSTrackingSeparatorToolbarItem {
    @nonobjc private var trackedSplitView: NSSplitView?
    @nonobjc private var trackedDivider = 0

    /// The split view followed.
    @objc var splitView: NSSplitView {
        get { trackedSplitView ?? NSSplitView() }
        set { trackedSplitView = newValue }
    }

    /// The divider followed.
    @objc var dividerIndex: Int {
        get { trackedDivider }
        set { trackedDivider = newValue }
    }
}
#endif
