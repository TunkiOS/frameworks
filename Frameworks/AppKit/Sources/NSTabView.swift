#if os(macOS)
import AppKitPrivate
import Foundation

/// What a tab view item keeps.
final class TabItemState {
    var identifier: Any?
    var label = ""
    var toolTip: String?
    var color = NSColor.controlColor
    var image: NSImage?
    var view: NSView?
    var viewController: NSViewController?
    weak var initialFirstResponder: NSView?
    weak var tabView: NSTabView?
}

@objc @implementation
extension NSTabViewItem {
    @nonobjc final let itemState = TabItemState()

    /// QUIRK: a new item has an empty view of its own. Observed from the
    /// view of an item made with -init on macOS 27.0.1; pinned by
    /// TabViewTests.
    @objc(initWithIdentifier:) init(identifier: Any?) {
        super.init()
        itemState.identifier = identifier
        itemState.view = NSView()
    }

    @objc override convenience init() { self.init(identifier: nil) }

    /// Makes a tab from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        itemState.read(coder)
    }

    /// Writes the tab to an archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { itemState.write(coder) }

    @objc var identifier: Any? {
        get { itemState.identifier }
        set { itemState.identifier = newValue }
    }

    @objc var color: NSColor {
        get { itemState.color }
        set { itemState.color = newValue }
    }

    @objc var label: String {
        get { itemState.label }
        set { itemState.label = newValue; itemState.tabView?.needsDisplay = true }
    }

    @objc var image: NSImage? {
        get { itemState.image }
        set { itemState.image = newValue; itemState.tabView?.needsDisplay = true }
    }

    /// The item's view, or its controller's.
    @objc var view: NSView? {
        get { itemState.view ?? itemState.viewController?.view }
        set {
            let old = view
            itemState.view = newValue
            if let tabView = itemState.tabView, tabView.selectedTabViewItem === self {
                old?.removeFromSuperview()
                tabView.showSelected()
            }
        }
    }

    @objc var viewController: NSViewController? {
        get { itemState.viewController }
        set {
            let old = view
            itemState.viewController = newValue
            // The controller's view takes the place of the item's own.
            if newValue != nil { itemState.view = nil }
            if let tabView = itemState.tabView, tabView.selectedTabViewItem === self {
                old?.removeFromSuperview()
                tabView.showSelected()
            }
        }
    }

    @objc var tabState: NSTabViewItem.State {
        itemState.tabView?.selectedTabViewItem === self ? .selectedTab : .backgroundTab
    }

    @objc var tabView: NSTabView? { itemState.tabView }

    @objc weak var initialFirstResponder: NSView? {
        get { itemState.initialFirstResponder }
        set { itemState.initialFirstResponder = newValue }
    }

    @objc var toolTip: String? {
        get { itemState.toolTip }
        set { itemState.toolTip = newValue }
    }

    /// The label's font: the tab view's, or the 13-point system font.
    @nonobjc final var labelFont: NSFont { itemState.tabView?.font ?? NSFont.systemFont(ofSize: 13) }

    /// QUIRK: the label's size is its text's in the tab view's font and 4
    /// points wider, truncated or not. Observed with -sizeOfLabel: against
    /// -[NSString sizeWithAttributes:] on macOS 27.0.1; pinned by
    /// TabViewTests.
    @objc(sizeOfLabel:) func sizeOfLabel(_ computeMin: Bool) -> NSSize {
        let text = (itemState.label as NSString).size(withAttributes: [.font: labelFont])
        return NSSize(width: text.width + 4, height: text.height)
    }

    @objc(drawLabel:inRect:) func drawLabel(_ shouldTruncateLabel: Bool, in labelRect: NSRect) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineBreakMode = shouldTruncateLabel ? .byTruncatingTail : .byClipping
        let selected = itemState.tabView?.selectedTabViewItem === self
        (itemState.label as NSString).draw(in: labelRect, withAttributes: [
            .font: labelFont, .paragraphStyle: style,
            .foregroundColor: selected ? NSColor.alternateSelectedControlTextColor : NSColor.controlTextColor,
        ])
    }
}

/// What a tab view keeps.
final class TabState {
    var items: [NSTabViewItem] = []
    var selected: NSTabViewItem?
    // QUIRK: a new tab view has its tabs on top, a bezel, the 13-point
    // system font and truncated labels, and draws its background. Observed
    // by reading a new tab view's properties on macOS 27.0.1; pinned by
    // TabViewTests.
    var side = NSTabView.TabPosition.top
    var border = NSTabView.TabViewBorderType.bezel
    var font = NSFont.systemFont(ofSize: 13)
    var allowsTruncatedLabels = true
    var drawsBackground = true
    var controlSize = NSControl.ControlSize.regular
    var controlTint = NSControlTint.defaultControlTint
}

@objc @implementation
extension NSTabView {
    @nonobjc final let tabState = TabState()

    /// Makes a tab view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedTabState(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }

    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    @nonobjc final var tabLayout: TabLayout {
        TabLayout(size: bounds.size.viewSize, side: TabSide(rawValue: Int(tabState.side.rawValue)) ?? .none,
                  border: TabBorder(rawValue: Int(tabState.border.rawValue)) ?? .none, controlSize: Int(tabState.controlSize.rawValue))
    }

    @objc var contentRect: NSRect { NSRect(tabLayout.content) }
    @objc var minimumSize: NSSize { NSSize(tabLayout.minimumSize) }

    /// The selected item's view, in the content rect.
    @nonobjc final func showSelected() {
        guard let view = tabState.selected?.view else { return needsDisplay = true }
        if view.superview !== self { addSubview(view) }
        view.frame = contentRect
        needsDisplay = true
    }

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        tabState.selected?.view?.frame = contentRect
    }

    // MARK: Items

    @objc var tabViewItems: [NSTabViewItem] {
        get { tabState.items }
        set {
            for item in tabState.items where !newValue.contains(where: { $0 === item }) { removeTabViewItem(item) }
            for item in newValue where !tabState.items.contains(where: { $0 === item }) { addTabViewItem(item) }
            tabState.items = newValue
        }
    }

    @objc var numberOfTabViewItems: Int { tabState.items.count }
    @objc(tabViewItemAtIndex:) func tabViewItem(at index: Int) -> NSTabViewItem { tabState.items[index] }

    @objc(indexOfTabViewItem:) func indexOfTabViewItem(_ tabViewItem: NSTabViewItem) -> Int {
        tabState.items.firstIndex { $0 === tabViewItem } ?? NSNotFound
    }

    @objc(indexOfTabViewItemWithIdentifier:) func indexOfTabViewItem(withIdentifier identifier: Any) -> Int {
        tabState.items.firstIndex { item in
            guard let mine = item.identifier else { return false }
            return (mine as AnyObject) === (identifier as AnyObject) || (mine as AnyObject).isEqual(identifier)
        } ?? NSNotFound
    }

    @objc var selectedTabViewItem: NSTabViewItem? { tabState.selected }

    @objc(addTabViewItem:) func addTabViewItem(_ tabViewItem: NSTabViewItem) { insertTabViewItem(tabViewItem, at: tabState.items.count) }

    /// The first item added is selected; the delegate hears of the new count after.
    @objc(insertTabViewItem:atIndex:) func insertTabViewItem(_ tabViewItem: NSTabViewItem, at index: Int) {
        tabState.items.insert(tabViewItem, at: min(max(index, 0), tabState.items.count))
        tabViewItem.itemState.tabView = self
        if tabState.selected == nil { selectTabViewItem(tabViewItem) }
        delegate?.tabViewDidChangeNumberOfTabViewItems?(self)
        needsDisplay = true
    }

    /// QUIRK: removing an item the tab view does not have raises
    /// NSInternalInconsistencyException. Observed on macOS 27.0.1; pinned
    /// by TabViewTests.
    @objc(removeTabViewItem:) func removeTabViewItem(_ tabViewItem: NSTabViewItem) {
        guard let index = tabState.items.firstIndex(where: { $0 === tabViewItem }) else {
            NSException(name: .internalInconsistencyException, reason: "Tab view item \(tabViewItem) is not contained in tab view \(self)").raise()
            return
        }
        tabState.items.remove(at: index)
        tabViewItem.view?.removeFromSuperview()
        tabViewItem.itemState.tabView = nil
        if tabState.selected === tabViewItem {
            tabState.selected = nil
            if !tabState.items.isEmpty { selectTabViewItem(tabState.items[min(index, tabState.items.count - 1)]) }
        }
        delegate?.tabViewDidChangeNumberOfTabViewItems?(self)
        needsDisplay = true
    }

    @objc weak var delegate: NSTabViewDelegate?

    // MARK: Selection

    /// The delegate may refuse; it hears before and after the change.
    @objc(selectTabViewItem:) func selectTabViewItem(_ tabViewItem: NSTabViewItem?) {
        guard let item = tabViewItem, item !== tabState.selected, tabState.items.contains(where: { $0 === item }) else { return }
        if delegate?.tabView?(self, shouldSelect: item) == false { return }
        delegate?.tabView?(self, willSelect: item)
        tabState.selected?.view?.removeFromSuperview()
        tabState.selected = item
        showSelected()
        if let first = item.initialFirstResponder { window?.makeFirstResponder(first) }
        delegate?.tabView?(self, didSelect: item)
    }

    @objc(selectTabViewItemAtIndex:) func selectTabViewItem(at index: Int) {
        guard tabState.items.indices.contains(index) else { return }
        selectTabViewItem(tabState.items[index])
    }

    @objc(selectTabViewItemWithIdentifier:) func selectTabViewItem(withIdentifier identifier: Any) {
        selectTabViewItem(at: indexOfTabViewItem(withIdentifier: identifier))
    }

    @objc(selectFirstTabViewItem:) func selectFirstTabViewItem(_ sender: Any?) { selectTabViewItem(at: 0) }
    @objc(selectLastTabViewItem:) func selectLastTabViewItem(_ sender: Any?) { selectTabViewItem(at: tabState.items.count - 1) }

    @objc(selectNextTabViewItem:) func selectNextTabViewItem(_ sender: Any?) {
        guard let selected = tabState.selected else { return selectTabViewItem(at: 0) }
        selectTabViewItem(at: indexOfTabViewItem(selected) + 1)
    }

    @objc(selectPreviousTabViewItem:) func selectPreviousTabViewItem(_ sender: Any?) {
        guard let selected = tabState.selected else { return }
        selectTabViewItem(at: indexOfTabViewItem(selected) - 1)
    }

    @objc(takeSelectedTabViewItemFromSender:) func takeSelectedTabViewItemFromSender(_ sender: Any?) {
        let selector = Selector(("indexOfSelectedItem"))
        guard let sender = sender as? NSObject, sender.responds(to: selector),
              let method = sender.method(for: selector) else { return }
        typealias IndexMethod = @convention(c) (NSObject, Selector) -> Int
        selectTabViewItem(at: unsafeBitCast(method, to: IndexMethod.self)(sender, selector))
    }

    // MARK: Settings

    @objc var tabViewType: NSTabView.TabType {
        get {
            switch tabState.side {
            case .top: return .topTabsBezelBorder
            case .left: return .leftTabsBezelBorder
            case .bottom: return .bottomTabsBezelBorder
            case .right: return .rightTabsBezelBorder
            default:
                switch tabState.border {
                case .bezel: return .noTabsBezelBorder
                case .line: return .noTabsLineBorder
                default: return .noTabsNoBorder
                }
            }
        }
        set {
            switch newValue {
            case .topTabsBezelBorder: (tabState.side, tabState.border) = (.top, .bezel)
            case .leftTabsBezelBorder: (tabState.side, tabState.border) = (.left, .bezel)
            case .bottomTabsBezelBorder: (tabState.side, tabState.border) = (.bottom, .bezel)
            case .rightTabsBezelBorder: (tabState.side, tabState.border) = (.right, .bezel)
            case .noTabsBezelBorder: (tabState.side, tabState.border) = (.none, .bezel)
            case .noTabsLineBorder: (tabState.side, tabState.border) = (.none, .line)
            default: (tabState.side, tabState.border) = (.none, .none)
            }
            showSelected()
        }
    }

    @objc var tabPosition: NSTabView.TabPosition {
        get { tabState.side }
        set { tabState.side = newValue; showSelected() }
    }

    @objc var tabViewBorderType: NSTabView.TabViewBorderType {
        get { tabState.border }
        set { tabState.border = newValue; showSelected() }
    }

    @objc var font: NSFont {
        get { tabState.font }
        set { tabState.font = newValue; needsDisplay = true }
    }

    @objc var allowsTruncatedLabels: Bool {
        get { tabState.allowsTruncatedLabels }
        set { tabState.allowsTruncatedLabels = newValue; needsDisplay = true }
    }

    @objc var drawsBackground: Bool {
        get { tabState.drawsBackground }
        set { tabState.drawsBackground = newValue; needsDisplay = true }
    }

    @objc var controlSize: NSControl.ControlSize {
        get { tabState.controlSize }
        set { tabState.controlSize = newValue; showSelected() }
    }

    @objc var controlTint: NSControlTint {
        get { tabState.controlTint }
        set { tabState.controlTint = newValue }
    }

    // MARK: Tabs

    /// Each item's tab, its label and 12 points either side, the row centred.
    @nonobjc final var tabRects: [NSRect] {
        tabLayout.tabs(labelWidths: tabState.items.map { Double($0.sizeOfLabel(false).width) }).map(NSRect.init)
    }

    @objc(tabViewItemAtPoint:) func tabViewItem(at point: NSPoint) -> NSTabViewItem? {
        tabRects.firstIndex { $0.contains(point) }.map { tabState.items[$0] }
    }

    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard let item = tabViewItem(at: convert(event.locationInWindow, from: nil)) else { return super.mouseDown(with: event) }
        selectTabViewItem(item)
    }

    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        switch tabState.border {
        case .none where tabState.side == .none:
            return
        case .line where tabState.side == .none:
            NSColor(white: 0, alpha: 0.18).setStroke()
            NSBezierPath(rect: bounds.insetBy(dx: 0.5, dy: 0.5)).stroke()
            return
        default:
            break
        }
        // The pane: a rounded box behind the content, the tabs over its edge.
        let pane = contentRect.insetBy(dx: -4.5, dy: -4.5)
        let path = NSBezierPath(roundedRect: pane, xRadius: 5, yRadius: 5)
        if tabState.drawsBackground {
            NSColor(white: 0, alpha: 0.04).setFill()
            path.fill()
        }
        NSColor(white: 0, alpha: 0.15).setStroke()
        path.stroke()
        let rects = tabRects
        guard let first = rects.first, let last = rects.last else { return }
        let bar = first.union(last)
        NSColor.controlColor.setFill()
        NSBezierPath(roundedRect: bar, xRadius: 6, yRadius: 6).fill()
        NSColor(white: 0, alpha: 0.2).setStroke()
        NSBezierPath(roundedRect: bar.insetBy(dx: 0.5, dy: 0.5), xRadius: 6, yRadius: 6).stroke()
        for (item, tab) in zip(tabState.items, rects) {
            if item === tabState.selected {
                NSColor.controlAccentColor.setFill()
                NSBezierPath(roundedRect: tab.insetBy(dx: 1, dy: 1), xRadius: 5, yRadius: 5).fill()
            }
            let height = item.sizeOfLabel(false).height
            item.drawLabel(tabState.allowsTruncatedLabels, in: NSRect(x: tab.minX + 6, y: tab.minY + ((tab.height - height) / 2).rounded(),
                                                                      width: tab.width - 12, height: height))
        }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeTabViewState(coder)
    }
}
#endif
