#if os(macOS)
import Foundation
import AppKitPrivate

/// The drawers there are, held without keeping them alive.
private enum DrawerRegistry {
    final class Entry { weak var drawer: NSDrawer?; init(_ drawer: NSDrawer) { self.drawer = drawer } }
    nonisolated(unsafe) static var entries: [Entry] = []

    static func add(_ drawer: NSDrawer) {
        entries.removeAll { $0.drawer == nil }
        entries.append(Entry(drawer))
    }

    static func drawers(of window: NSWindow) -> [NSDrawer] {
        entries.compactMap(\.drawer).filter { $0.parentWindow === window }
    }
}

@objc @implementation
extension NSDrawer {
    private weak var parent: NSWindow?
    private var content: NSView?
    private var preferred = NSRectEdge.maxX
    private var openEdge = NSRectEdge.maxX
    private weak var drawerDelegate: NSDrawerDelegate?
    private var drawerState = 0
    private var size = NSSize(width: 0, height: 0)
    private var minimum = NSSize.zero
    private var maximum = NSSize.zero
    private var leading: CGFloat = 0
    private var trailing: CGFloat = 0
    /// The borderless window the content shows in while the drawer is open.
    private var host: NSWindow?

    /// Makes a drawer of no size.
    @objc override init() { super.init() }

    /// Makes a drawer from an archive: its sizes, edge, offsets and parent window.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedDrawerState(coder)
        openEdge = preferred
        DrawerRegistry.add(self)
    }

    @objc(initWithContentSize:preferredEdge:) convenience init(contentSize: NSSize, preferredEdge edge: NSRectEdge) {
        self.init()
        size = contentSize
        preferred = edge
        openEdge = edge
        DrawerRegistry.add(self)
    }

    /// Moving a drawer to another window closes it first.
    @objc unowned(unsafe) var parentWindow: NSWindow? {
        willSet { if drawerState != 0 { closeNow() } }
        didSet {
            parent = parentWindow
            DrawerRegistry.add(self)
        }
    }

    @objc var contentView: NSView? {
        get { content }
        set {
            content = newValue
            if let host { host.contentView = newValue }
        }
    }

    @objc var preferredEdge: NSRectEdge { get { preferred } set { preferred = newValue } }
    @objc unowned(unsafe) var delegate: (any NSDrawerDelegate)? { didSet { drawerDelegate = delegate } }
    @objc var state: Int { drawerState }
    @objc var edge: NSRectEdge { drawerState == 0 ? preferred : openEdge }

    /// A new size goes to the delegate, which may change it, and is then kept within the limits.
    @objc var contentSize: NSSize {
        get { size }
        set {
            var proposed = newValue
            if let drawerDelegate, drawerDelegate.responds(to: #selector(NSDrawerDelegate.drawerWillResizeContents(_:to:))) {
                proposed = drawerDelegate.drawerWillResizeContents!(self, to: proposed)
            }
            let clamped = DrawerGeometry.clamp((Double(proposed.width), Double(proposed.height)),
                                               min: (Double(minimum.width), Double(minimum.height)),
                                               max: (Double(maximum.width), Double(maximum.height)))
            size = NSSize(width: clamped.width, height: clamped.height)
            if drawerState == 2 { place() }
        }
    }

    @objc var minContentSize: NSSize { get { minimum } set { minimum = newValue } }
    @objc var maxContentSize: NSSize { get { maximum } set { maximum = newValue } }
    @objc var leadingOffset: CGFloat { get { leading } set { leading = newValue; if drawerState == 2 { place() } } }
    @objc var trailingOffset: CGFloat { get { trailing } set { trailing = newValue; if drawerState == 2 { place() } } }

    @objc func open() { open(on: preferred) }
    @objc(open:) func open(_ sender: Any?) { open() }

    /// Opens on the edge, if there is a parent and the delegate agrees; an open drawer stays where it is.
    @objc(openOnEdge:) func open(on edge: NSRectEdge) {
        guard drawerState == 0, let parent else { return }
        if let drawerDelegate, drawerDelegate.responds(to: #selector(NSDrawerDelegate.drawerShouldOpen(_:))),
           !drawerDelegate.drawerShouldOpen!(self) { return }
        openEdge = edge
        post("NSDrawerWillOpenNotification", #selector(NSDrawerDelegate.drawerWillOpen(_:)))
        drawerState = 1
        let window = NSWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        window.contentView = content
        host = window
        place()
        parent.addChildWindow(window, ordered: .below)
        if parent.isVisible { window.orderFront(nil) }
        drawerState = 2
        post("NSDrawerDidOpenNotification", #selector(NSDrawerDelegate.drawerDidOpen(_:)))
    }

    @objc func close() {
        guard drawerState == 2 || drawerState == 1 else { return }
        if let drawerDelegate, drawerDelegate.responds(to: #selector(NSDrawerDelegate.drawerShouldClose(_:))),
           !drawerDelegate.drawerShouldClose!(self) { return }
        post("NSDrawerWillCloseNotification", #selector(NSDrawerDelegate.drawerWillClose(_:)))
        drawerState = 3
        closeNow()
        post("NSDrawerDidCloseNotification", #selector(NSDrawerDelegate.drawerDidClose(_:)))
    }

    @objc(close:) func close(_ sender: Any?) { close() }

    @objc(toggle:) func toggle(_ sender: Any?) {
        if drawerState == 2 || drawerState == 1 { close() } else { open() }
    }

    /// Takes the host window away without asking or telling anyone.
    @nonobjc private final func closeNow() {
        if let host {
            parent?.removeChildWindow(host)
            host.contentView = nil
            host.orderOut(nil)
        }
        host = nil
        drawerState = 0
    }

    /// Puts the host window outside the parent's frame at the open edge.
    @nonobjc private final func place() {
        guard let host, let parent else { return }
        let frame = parent.frame
        let rect = DrawerGeometry.frame(parent: PlainRect(x: Double(frame.minX), y: Double(frame.minY), width: Double(frame.width), height: Double(frame.height)),
                                        edge: DrawerGeometry.Edge(rawValue: Int(openEdge.rawValue)) ?? .maxX,
                                        contentSize: (Double(size.width), Double(size.height)),
                                        leadingOffset: Double(leading), trailingOffset: Double(trailing))
        host.setFrame(NSRect(x: rect.x, y: rect.y, width: rect.width, height: rect.height), display: false)
    }

    @nonobjc private final func post(_ name: String, _ selector: Selector) {
        let notification = Notification(name: Notification.Name(name), object: self)
        NotificationCenter.default.post(notification)
        if let drawerDelegate = drawerDelegate as? NSObject, drawerDelegate.responds(to: selector) {
            _ = drawerDelegate.perform(selector, with: notification)
        }
    }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeDrawerState(coder)
    }
}

@objc(NSDrawers) @implementation
extension NSWindow {
    @objc var drawers: [NSDrawer]? {
        let found = DrawerRegistry.drawers(of: self)
        return found.isEmpty ? nil : found
    }
}
#endif
