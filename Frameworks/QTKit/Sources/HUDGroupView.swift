// A row of views over a movie, and its items. No header declares them: their methods and
// what they do were observed in the system's framework, on macOS 27.0.1.
import AppKit
import QTKitPrivate

/// A view in a group, with the smallest and largest size it may have.
@objc(QTHUDGroupViewItem)
public class QTHUDGroupViewItem: NSObject, NSCoding {
    final var layout = GroupLayout.Item()
    fileprivate final weak var group: QTHUDGroupView?
    private final var content: NSView?

    public override init() { super.init() }

    public required init?(coder: NSCoder) {
        super.init()
        func number(_ key: String) -> Double { coder.decodeDouble(forKey: "QTHUDGroupViewItem" + key) }
        layout = GroupLayout.Item(minimum: MovieSize(width: number("MinWidthKey"), height: number("MinHeightKey")),
                                  maximum: MovieSize(width: number("MaxWidthKey"), height: number("MaxHeightKey")),
                                  isHidden: coder.decodeBool(forKey: "QTHUDGroupViewItemIsHiddenKey"))
        content = coder.decodeObject(forKey: "QTHUDGroupViewItemViewKey") as? NSView
        group = coder.decodeObject(forKey: "QTHUDGroupViewItemGroupViewKey") as? QTHUDGroupView
    }

    public func encode(with coder: NSCoder) {
        func encode(_ value: Double, _ key: String) { coder.encode(value, forKey: "QTHUDGroupViewItem" + key) }
        encode(layout.minimum.width, "MinWidthKey")
        encode(layout.minimum.height, "MinHeightKey")
        encode(layout.maximum.width, "MaxWidthKey")
        encode(layout.maximum.height, "MaxHeightKey")
        coder.encode(layout.isHidden, forKey: "QTHUDGroupViewItemIsHiddenKey")
        coder.encode(content, forKey: "QTHUDGroupViewItemViewKey")
        coder.encodeConditionalObject(group, forKey: "QTHUDGroupViewItemGroupViewKey")
    }

    /// Observers are told by the setters themselves, and only of changes.
    public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        !["groupView", "hidden", "minSize", "maxSize", "view"].contains(key) && super.automaticallyNotifiesObservers(forKey: key)
    }

    private func change(_ key: String, _ body: () -> Void) {
        willChangeValue(forKey: key)
        body()
        didChangeValue(forKey: key)
        group?.setNeedsLayout()
    }

    /// The group it is in, which sets this itself.
    @objc public var groupView: NSView? {
        get { group }
        set { if newValue !== group { change("groupView") { group = newValue as? QTHUDGroupView } } }
    }

    /// The smallest size. It may be larger than the largest, and then wins over it.
    @objc public var minSize: NSSize {
        get { NSSize(width: layout.minimum.width, height: layout.minimum.height) }
        set { if newValue != minSize { change("minSize") { layout.minimum = MovieSize(width: newValue.width, height: newValue.height) } } }
    }

    /// The largest size, without a limit at first.
    @objc public var maxSize: NSSize {
        get { NSSize(width: layout.maximum.width, height: layout.maximum.height) }
        set { if newValue != maxSize { change("maxSize") { layout.maximum = MovieSize(width: newValue.width, height: newValue.height) } } }
    }

    /// Whether the group leaves it out: there is no room for it, and its view is taken out of
    /// the group at the next layout. The view itself isn't hidden.
    @objc(hidden) public var isHidden: Bool {
        @objc(isHidden) get { layout.isHidden }
        @objc(setHidden:) set { if newValue != isHidden { change("hidden") { layout.isHidden = newValue } } }
    }

    /// The view, which the group's next layout makes a subview of the group.
    @objc public var view: NSView? {
        get { content }
        set {
            guard newValue !== content else { return }
            change("view") {
                let old = content
                content = newValue
                if let group, old?.superview === group { old?.removeFromSuperview() }
            }
        }
    }

    public override var description: String {
        func text(_ size: NSSize) -> String { "{\(NSNumber(value: size.width)), \(NSNumber(value: size.height))}" }
        return "<\(NSStringFromClass(Self.self)): \(Unmanaged.passUnretained(self).toOpaque())>"
            + "{minSize = \(text(minSize)), maxSize = \(text(maxSize)), hidden = \(isHidden ? "YES" : "NO"), view = \(view.map { "\($0)" } ?? "(null)")}"
    }
}

/// Views side by side. `GroupLayout` says where each goes.
@objc(QTHUDGroupView)
public class QTHUDGroupView: NSView {
    private final var members: [QTHUDGroupViewItem] = []
    private final var isStale = false

    public override init(frame: NSRect) { super.init(frame: frame) }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        members = coder.decodeObject(forKey: "QTHUDGroupViewItemsKey") as? [QTHUDGroupViewItem] ?? []
        for item in members { item.group = self }
        isStale = !members.isEmpty
    }

    public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(members, forKey: "QTHUDGroupViewItemsKey")
    }

    public override class func automaticallyNotifiesObservers(forKey key: String) -> Bool {
        key != "items" && super.automaticallyNotifiesObservers(forKey: key)
    }

    /// The items, from the left. The views of those that go are taken out at once, and those
    /// of new ones become subviews at the next layout.
    @objc public var items: [QTHUDGroupViewItem]! {
        get { members }
        set {
            let new = newValue ?? []
            guard new != members else { return }
            willChangeValue(forKey: "items")
            for item in members where item.group === self && !new.contains(item) {
                if let view = item.view, view.superview === self { view.removeFromSuperview() }
                item.groupView = nil
            }
            members = new
            for item in members { item.groupView = self }
            didChangeValue(forKey: "items")
            setNeedsLayout()
        }
    }

    public override func replaceSubview(_ old: NSView, with new: NSView) {
        super.replaceSubview(old, with: new)
        members.first { $0.view === old }?.view = new
    }

    // MARK: Layout

    private var layouts: [GroupLayout.Item] { members.map(\.layout) }
    private var frames: [NSRect] {
        GroupLayout.frames(of: layouts, in: MovieSize(width: bounds.width, height: bounds.height)).map(NSRect.init)
    }

    /// The smallest size with room for every item that isn't hidden.
    @objc public var minSize: NSSize {
        let size = GroupLayout.minimumSize(of: layouts)
        return NSSize(width: size.width, height: size.height)
    }

    /// The largest size its items fill.
    @objc public var maxSize: NSSize {
        let size = GroupLayout.maximumSize(of: layouts)
        return NSSize(width: size.width, height: size.height)
    }

    /// Whether views will be moved before it is drawn next.
    public override var needsLayout: Bool {
        get { isStale }
        set { isStale = newValue }
    }

    @objc public func setNeedsLayout() {
        needsLayout = true
        needsDisplay = true
    }

    @objc public func layoutIfNeeded() {
        guard isStale else { return }
        layoutSubviews()
        isStale = false
    }

    /// Moves every view to its place now, puts in those that aren't there yet, and takes out
    /// those of hidden items.
    @objc public func layoutSubviews() {
        for (item, frame) in zip(members, frames) {
            guard let view = item.view else { continue }
            let isIn = view.superview === self
            if item.isHidden {
                if isIn { view.removeFromSuperview() }
                continue
            }
            view.frame = frame
            if !isIn { addSubview(view) }
        }
    }

    public override func viewWillDraw() {
        layoutIfNeeded()
        super.viewWillDraw()
    }

    /// Where the first item goes.
    ///
    /// QUIRK: whatever the index, it is the first item's place, also when there is no item
    /// with that index. Observed on macOS 27.0.1; pinned by `checkGroup` in
    /// `Tests/Undeclared.m`.
    @objc(rectForItemAtIndex:)
    public func rectForItem(at index: UInt) -> NSRect { frames.first ?? .zero }

    /// Writes where the first items go, as many as there are indexes.
    ///
    /// QUIRK: which indexes they are makes no difference. Observed on macOS 27.0.1; pinned by
    /// `checkGroup` in `Tests/Undeclared.m`.
    @objc(getRects:forItemsAtIndexes:)
    public func getRects(_ rects: UnsafeMutablePointer<NSRect>?, forItemsAt indexes: NSIndexSet?) {
        guard let rects, let indexes else { return }
        for (place, frame) in frames.prefix(indexes.count).enumerated() { rects[place] = frame }
    }

    public override func resizeSubviews(withOldSize oldSize: NSSize) { setNeedsLayout() }
    public override func setFrameSize(_ size: NSSize) {
        super.setFrameSize(size)
        setNeedsLayout()
    }
    public override func setBoundsSize(_ size: NSSize) {
        super.setBoundsSize(size)
        setNeedsLayout()
    }
    public override func setBoundsOrigin(_ origin: NSPoint) {
        super.setBoundsOrigin(origin)
        setNeedsLayout()
    }
}
