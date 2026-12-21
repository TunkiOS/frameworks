#if os(macOS)
import AppKitPrivate
import Foundation

/// How many status items have been made, which numbers their default autosave names.
private enum StatusItemSerials {
    nonisolated(unsafe) static var next = 0
}

@objc @implementation
extension NSStatusItem {
    private weak var itemBar: NSStatusBar?
    private var itemLength: CGFloat = CGFloat(StatusItemLayout.variableLength)
    private var itemMenu: NSMenu?
    private var itemButton: NSStatusBarButton?
    private var itemBehavior: NSStatusItem.Behavior = []
    private var itemVisible = true
    private var itemSerial = 0
    private var itemAutosaveName: String?
    private weak var itemExpandedDelegate: (any NSStatusItemExpandedInterfaceDelegate)?
    private var itemView: NSView?
    private var itemWindow: NSWindow?
    private var itemDoubleAction: Selector?
    private var itemHighlightMode = false
    private var itemToolTip: String?
    private var itemActionMask = StatusItemLayout.defaultActionMask

    /// Joins the bar with the length: the item gets its number, its button and its window.
    @nonobjc final func attach(to bar: NSStatusBar, length: CGFloat) {
        itemBar = bar
        itemLength = length
        itemSerial = StatusItemSerials.next
        StatusItemSerials.next += 1
        let thickness = bar.thickness
        let button = NSStatusBarButton(frame: NSRect(x: 0, y: 0, width: thickness, height: thickness))
        // Untitled, borderless, the image before the title.
        button.title = ""
        button.isBordered = false
        button.imagePosition = .imageLeading
        button.statusItem = self
        itemButton = button
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: thickness, height: thickness), styleMask: [],
                              backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        itemWindow = window
        layOut()
    }

    /// Sizes the button, or the view, and the window to the item's width and the bar's thickness.
    @nonobjc final func layOut() {
        let thickness = Double(itemBar?.thickness ?? CGFloat(StatusItemLayout.systemThickness))
        let content: NSView? = itemView ?? itemButton
        var contentWidth = 0.0
        if itemView == nil, let button = itemButton {
            // A button with nothing to show takes no room of its own.
            let empty = button.title.isEmpty && button.image == nil
            let natural = empty ? 0 : button.intrinsicContentSize.width
            contentWidth = natural > 0 ? Double(natural) : 0
        } else if let itemView {
            contentWidth = Double(itemView.frame.width)
        }
        let width = StatusItemLayout.width(forLength: Double(itemLength), contentWidth: contentWidth, thickness: thickness)
        let size = NSSize(width: width, height: thickness)
        if let content {
            content.setFrameSize(size)
            if itemWindow?.contentView !== content { itemWindow?.contentView = content }
        }
        itemWindow?.setContentSize(size)
    }

    /// The bar the item was made in.
    @objc weak var statusBar: NSStatusBar? { itemBar }

    /// The room the item takes; setting it sizes the item again.
    @objc var length: CGFloat {
        get { itemLength }
        set {
            itemLength = newValue
            layOut()
        }
    }

    /// The menu.
    @objc var menu: NSMenu? {
        get { itemMenu }
        set { itemMenu = newValue }
    }

    /// The button, unless a view of the app's stands in for it.
    /// QUIRK: an item showing a view has no button; observed on macOS 27.0.1 with NSStatusItem.button after setting view, pinned by StatusBarTests.
    @objc var button: NSStatusBarButton? { itemView == nil ? itemButton : nil }

    /// What the user may do with the item.
    @objc var behavior: NSStatusItem.Behavior {
        get { itemBehavior }
        set { itemBehavior = newValue }
    }

    /// Whether the item is shown; yes at first.
    @objc(visible) var isVisible: Bool {
        @objc(isVisible) get { itemVisible }
        set { itemVisible = newValue }
    }

    /// The autosave name, "Item-" and the item's number unless set.
    @objc var autosaveName: NSStatusItem.AutosaveName! {
        get { itemAutosaveName ?? StatusItemLayout.defaultAutosaveName(serial: itemSerial) }
        set { itemAutosaveName = newValue }
    }

    /// The object told about the expanded interface.
    @objc weak var expandedInterfaceDelegate: (any NSStatusItemExpandedInterfaceDelegate)? {
        get { itemExpandedDelegate }
        set { itemExpandedDelegate = newValue }
    }

    /// No expanded interface opens here.
    @objc var expandedInterfaceSession: NSStatusItemExpandedInterfaceSession? { nil }

    /// A view shown in place of the button; the item takes its size.
    @objc var view: NSView? {
        get { itemView }
        set {
            itemView = newValue
            if newValue == nil, let itemButton { itemWindow?.contentView = itemButton }
            layOut()
        }
    }

    /// The button's target.
    @objc weak var target: AnyObject? {
        get { itemButton?.target }
        set { itemButton?.target = newValue }
    }

    /// The button's action.
    @objc var action: Selector? {
        get { itemButton?.action }
        set { itemButton?.action = newValue }
    }
}

@objc(NSStatusItemDeprecated) @implementation
extension NSStatusItem {
    /// The double-click action, kept for the item.
    @objc var doubleAction: Selector? {
        get { itemDoubleAction }
        set { itemDoubleAction = newValue }
    }

    /// The button's title.
    @objc var title: String? {
        get { button?.title }
        set { button?.title = newValue ?? "" }
    }

    /// The button's title, without attributes kept.
    @objc var attributedTitle: NSAttributedString? {
        get { button.map { NSAttributedString(string: $0.title) } }
        set { button?.title = newValue?.string ?? "" }
    }

    /// The button's image.
    @objc var image: NSImage? {
        get { button?.image }
        set { button?.image = newValue }
    }

    /// The button's alternate image.
    @objc var alternateImage: NSImage? {
        get { button?.alternateImage }
        set { button?.alternateImage = newValue }
    }

    /// Whether the button is enabled.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { button?.isEnabled ?? true }
        set { button?.isEnabled = newValue }
    }

    /// Whether the item highlights while clicked, kept for the item.
    @objc var highlightMode: Bool {
        get { itemHighlightMode }
        set { itemHighlightMode = newValue }
    }

    /// The tool tip, kept for the item.
    @objc var toolTip: String? {
        get { itemToolTip }
        set { itemToolTip = newValue }
    }

    /// Sets the events that send the button's action; the events set before.
    @objc(sendActionOn:) func sendAction(on mask: NSEvent.EventTypeMask) -> Int {
        let previous = itemActionMask
        itemActionMask = mask.rawValue
        _ = button?.sendAction(on: mask)
        return Int(previous)
    }

    /// Draws nothing: the bar is not drawn here.
    @objc(drawStatusBarBackgroundInRect:withHighlight:) func drawStatusBarBackground(in rect: NSRect, withHighlight highlight: Bool) {}

    /// Opens the menu from the item: its items are validated as before a menu opens.
    @objc(popUpStatusItemMenu:) func popUpMenu(_ menu: NSMenu) { menu.update() }
}
#endif
