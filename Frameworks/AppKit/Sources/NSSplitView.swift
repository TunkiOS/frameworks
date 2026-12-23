#if os(macOS)
import AppKitPrivate
import Foundation

/// What a split view keeps.
final class SplitState {
    var vertical = false
    // QUIRK: a new split view has the thick divider style, 9 points, and
    // a clear divider colour. Observed on a new split view on macOS 27.0.1;
    // pinned by ContainerTests.
    var dividerStyle = NSSplitView.DividerStyle.thick
    var autosaveName: String?
    var holdingPriorities: [NSLayoutConstraint.Priority] = []
    var arrangesAllSubviews = true
    var arranged: [NSView] = []
    var dragging: (index: Int, start: CGFloat, position: CGFloat)?
}

@objc @implementation
extension NSSplitView {
    @nonobjc final let splitState = SplitState()

    /// Makes a split view from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedSplitState(coder)
    }

    @objc(initWithFrame:) override init(frame frameRect: NSRect) { super.init(frame: frameRect) }
    @objc override init() { super.init() }

    /// The panes: every subview, or the arranged ones.
    @nonobjc final var panes: [NSView] { splitState.arrangesAllSubviews ? subviews : splitState.arranged }

    @objc(flipped) public override var isFlipped: Bool { @objc(isFlipped) get { true } }

    @objc(vertical) var isVertical: Bool {
        @objc(isVertical) get { splitState.vertical }
        set { splitState.vertical = newValue }
    }

    @objc var dividerStyle: NSSplitView.DividerStyle {
        get { splitState.dividerStyle }
        set { splitState.dividerStyle = newValue; needsDisplay = true }
    }

    @objc var autosaveName: NSSplitView.AutosaveName? {
        get { splitState.autosaveName }
        set { splitState.autosaveName = newValue }
    }

    @objc weak var delegate: NSSplitViewDelegate?

    @objc var dividerThickness: CGFloat {
        switch splitState.dividerStyle {
        case .thin: return 1
        case .paneSplitter: return 10
        default: return 9
        }
    }

    @objc var dividerColor: NSColor { .clear }

    @objc(holdingPriorityForSubviewAtIndex:) func holdingPriorityForSubview(at subviewIndex: Int) -> NSLayoutConstraint.Priority {
        splitState.holdingPriorities.indices.contains(subviewIndex) ? splitState.holdingPriorities[subviewIndex] : .defaultLow
    }

    @objc(setHoldingPriority:forSubviewAtIndex:) func setHoldingPriority(_ priority: NSLayoutConstraint.Priority, forSubviewAt subviewIndex: Int) {
        guard subviewIndex >= 0 else { return }
        while splitState.holdingPriorities.count <= subviewIndex { splitState.holdingPriorities.append(.defaultLow) }
        splitState.holdingPriorities[subviewIndex] = priority
    }

    /// QUIRK: a pane is collapsed only when it is hidden; one squeezed to no
    /// size is not. Observed with -isSubviewCollapsed: after
    /// -setPosition:ofDividerAtIndex: moved a divider to 0 and after hiding
    /// a pane, on macOS 27.0.1; pinned by ContainerTests.
    @objc(isSubviewCollapsed:) func isSubviewCollapsed(_ subview: NSView) -> Bool { subview.isHidden }

    /// QUIRK: a divider that does not exist reports -1 for both limits.
    /// Observed with index 5 of a split view with two panes on macOS
    /// 27.0.1; pinned by ContainerTests.
    @objc(minPossiblePositionOfDividerAtIndex:) func minPossiblePositionOfDivider(at dividerIndex: Int) -> CGFloat {
        let panes = self.panes
        guard dividerIndex >= 0, dividerIndex + 1 < panes.count else { return -1 }
        return splitState.vertical ? panes[dividerIndex].frame.minX : panes[dividerIndex].frame.minY
    }

    @objc(maxPossiblePositionOfDividerAtIndex:) func maxPossiblePositionOfDivider(at dividerIndex: Int) -> CGFloat {
        let panes = self.panes
        guard dividerIndex >= 0, dividerIndex + 1 < panes.count else { return -1 }
        return (splitState.vertical ? panes[dividerIndex + 1].frame.maxX : panes[dividerIndex + 1].frame.maxY) - dividerThickness
    }

    /// The delegate's -splitView:shouldAdjustSizeOfSubview:, YES without one.
    @nonobjc private final func shouldAdjust(_ pane: NSView) -> Bool {
        delegate?.splitView?(self, shouldAdjustSizeOfSubview: pane) ?? true
    }

    /// Each pane keeps its share of the split view, the last pane takes
    /// what is left; with holding priorities that differ, the pane holding
    /// least takes up the change instead.
    @objc func adjustSubviews() {
        let panes = self.panes
        guard !panes.isEmpty else { return }
        let vertical = splitState.vertical
        let total = Double(vertical ? bounds.width : bounds.height)
        // Laid out once there is room: squeezed into nothing, the panes'
        // own subviews would lose their layout.
        guard total > 0 else { return }
        let center = NotificationCenter.default
        center.post(name: NSNotification.Name("NSSplitViewWillResizeSubviewsNotification"), object: self)
        let sizes = panes.map { Double(vertical ? $0.frame.width : $0.frame.height) }
        let hidden = panes.map(\.isHidden)
        let priorities = panes.indices.map { holdingPriorityForSubview(at: $0).rawValue }
        let thickness = Double(dividerThickness)
        let laid: [Double]
        if Set(priorities).count > 1 {
            laid = SplitLayout.prioritized(sizes: sizes, hidden: hidden, priorities: priorities,
                                           limits: panes.map { _ in (0, .greatestFiniteMagnitude) }, total: total, thickness: thickness)
        } else {
            laid = SplitLayout.proportional(sizes: sizes, hidden: hidden, adjustable: panes.map(shouldAdjust), total: total, thickness: thickness)
        }
        var offset: CGFloat = 0
        for (index, pane) in panes.enumerated() {
            let size = CGFloat(laid[index])
            defer { offset += size + CGFloat(thickness) }
            guard !hidden[index] else { continue }
            let frame = vertical ? NSRect(x: offset, y: 0, width: size, height: bounds.height) : NSRect(x: 0, y: offset, width: bounds.width, height: size)
            if pane.frame != frame { pane.frame = frame }
        }
        needsDisplay = true
        center.post(name: NSNotification.Name("NSSplitViewDidResizeSubviewsNotification"), object: self)
    }

    /// QUIRK: the delegate's limits and position apply to a divider moved
    /// in code as well as by a drag: it is asked for the lowest, the
    /// highest, then the position. Observed with a delegate that logs its
    /// calls and -setPosition:ofDividerAtIndex: on macOS 27.0.1; pinned by
    /// ContainerTests.
    @objc(setPosition:ofDividerAtIndex:) func setPosition(_ position: CGFloat, ofDividerAt dividerIndex: Int) {
        let panes = self.panes
        guard dividerIndex >= 0, dividerIndex + 1 < panes.count else { return }
        var position = position
        if let delegate = delegate {
            if let minimum = delegate.splitView?(self, constrainMinCoordinate: minPossiblePositionOfDivider(at: dividerIndex), ofSubviewAt: dividerIndex) {
                position = max(position, minimum)
            }
            if let maximum = delegate.splitView?(self, constrainMaxCoordinate: maxPossiblePositionOfDivider(at: dividerIndex), ofSubviewAt: dividerIndex) {
                position = min(position, maximum)
            }
            if let constrained = delegate.splitView?(self, constrainSplitPosition: position, ofSubviewAt: dividerIndex) {
                position = constrained
            }
        }
        let vertical = splitState.vertical
        let first = panes[dividerIndex], second = panes[dividerIndex + 1]
        let start = vertical ? first.frame.minX : first.frame.minY
        let end = vertical ? second.frame.maxX : second.frame.maxY
        let thickness = dividerThickness
        let unlimited = (minimum: 0.0, maximum: Double.greatestFiniteMagnitude)
        let place = CGFloat(SplitLayout.position(Double(position), start: Double(start), end: Double(end), thickness: Double(thickness),
                                                 first: unlimited, second: unlimited))
        if vertical {
            first.frame = NSRect(x: start, y: 0, width: place - start, height: bounds.height)
            second.frame = NSRect(x: place + thickness, y: 0, width: end - place - thickness, height: bounds.height)
        } else {
            first.frame = NSRect(x: 0, y: start, width: bounds.width, height: place - start)
            second.frame = NSRect(x: 0, y: place + thickness, width: bounds.width, height: end - place - thickness)
        }
        NotificationCenter.default.post(name: NSNotification.Name("NSSplitViewDidResizeSubviewsNotification"), object: self)
        needsDisplay = true
    }

    @objc(setFrameSize:) public override func setFrameSize(_ newSize: NSSize) {
        let old = frame.size
        super.setFrameSize(newSize)
        // A split view lays its panes out as it changes, autoresizing or not.
        if old != newSize, !autoresizesSubviews { resizeSubviews(withOldSize: old) }
    }

    /// The delegate lays the panes out, when it says how; else -adjustSubviews does.
    @objc(resizeSubviewsWithOldSize:) public override func resizeSubviews(withOldSize oldSize: NSSize) {
        if let delegate = delegate, delegate.responds(to: #selector(NSSplitViewDelegate.splitView(_:resizeSubviewsWithOldSize:))) {
            delegate.splitView?(self, resizeSubviewsWithOldSize: oldSize)
        } else {
            adjustSubviews()
        }
    }

    /// The dividers' rectangles, one after each pane but the last.
    @nonobjc final var dividerRects: [NSRect] {
        let thickness = dividerThickness
        return panes.dropLast().map { pane in
            let frame = pane.isHidden ? NSRect(origin: pane.frame.origin, size: .zero) : pane.frame
            return splitState.vertical ? NSRect(x: frame.maxX, y: 0, width: thickness, height: bounds.height)
                : NSRect(x: 0, y: frame.maxY, width: bounds.width, height: thickness)
        }
    }

    @objc(drawDividerInRect:) func drawDivider(in rect: NSRect) {
        NSColor.separatorColor.setFill()
        let line = splitState.vertical ? NSRect(x: rect.midX.rounded(.down), y: rect.minY, width: 1, height: rect.height)
            : NSRect(x: rect.minX, y: rect.midY.rounded(.down), width: rect.width, height: 1)
        line.fill()
    }

    @objc(drawRect:) public override func draw(_ dirtyRect: NSRect) {
        for divider in dividerRects { drawDivider(in: divider) }
    }

    /// The divider under a point, a few points either side of it.
    @nonobjc private final func divider(at point: NSPoint) -> Int? {
        let grow: CGFloat = 3
        return dividerRects.firstIndex { $0.insetBy(dx: splitState.vertical ? -grow : 0, dy: splitState.vertical ? 0 : -grow).contains(point) }
    }

    @objc(hitTest:) public override func hitTest(_ point: NSPoint) -> NSView? {
        guard !isHidden, frame.contains(point) else { return nil }
        if let superview, divider(at: convert(point, from: superview)) != nil { return self }
        return super.hitTest(point)
    }

    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        guard let index = divider(at: point) else { return }
        let rect = dividerRects[index]
        splitState.dragging = (index, splitState.vertical ? point.x : point.y, splitState.vertical ? rect.minX : rect.minY)
    }

    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        guard let dragging = splitState.dragging else { return }
        let point = convert(event.locationInWindow, from: nil)
        setPosition(dragging.position + (splitState.vertical ? point.x : point.y) - dragging.start, ofDividerAt: dragging.index)
    }

    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) { splitState.dragging = nil }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeSplitViewState(coder)
    }
}

@objc(NSSplitViewArrangedSubviews) @implementation
extension NSSplitView {
    @objc var arrangesAllSubviews: Bool {
        get { splitState.arrangesAllSubviews }
        set {
            // The panes stay what they were when every subview stops being one.
            if !newValue, splitState.arrangesAllSubviews { splitState.arranged = subviews }
            splitState.arrangesAllSubviews = newValue
        }
    }

    @objc var arrangedSubviews: [NSView] { panes }

    /// QUIRK: an added pane is not laid out until -adjustSubviews runs or
    /// the split view resizes. Observed from the zero frames of panes
    /// added to a 200 by 100 split view on macOS 27.0.1; pinned by
    /// ContainerTests.
    @objc(addArrangedSubview:) func addArrangedSubview(_ view: NSView) {
        if !splitState.arrangesAllSubviews { splitState.arranged.removeAll { $0 === view }; splitState.arranged.append(view) }
        if view.superview !== self || splitState.arrangesAllSubviews && subviews.last !== view { addSubview(view) }
    }

    /// A pane at a place among the panes: before the one there, else last.
    @objc(insertArrangedSubview:atIndex:) func insertArrangedSubview(_ view: NSView, at index: Int) {
        var list = panes.filter { $0 !== view }
        let place = max(0, min(index, list.count))
        let following = place < list.count ? list[place] : nil
        list.insert(view, at: place)
        if !splitState.arrangesAllSubviews { splitState.arranged = list }
        // With every subview a pane, the subviews' order is the panes'.
        if view.superview === self, splitState.arrangesAllSubviews { view.removeFromSuperview() }
        if view.superview !== self {
            if let following { addSubview(view, positioned: .below, relativeTo: following) } else { addSubview(view) }
        }
    }

    /// QUIRK: with every subview a pane, removing a pane removes the
    /// subview. Observed from the removed pane's superview on macOS 27.0.1;
    /// pinned by ContainerTests.
    @objc(removeArrangedSubview:) func removeArrangedSubview(_ view: NSView) {
        if splitState.arrangesAllSubviews {
            if view.superview === self { view.removeFromSuperview() }
        } else {
            splitState.arranged.removeAll { $0 === view }
        }
    }
}

@objc(NSDeprecated) @implementation
extension NSSplitView {
    @objc(setIsPaneSplitter:) func setIsPaneSplitter(_ flag: Bool) { dividerStyle = flag ? .paneSplitter : .thick }
    @objc func isPaneSplitter() -> Bool { splitState.dividerStyle == .paneSplitter }
}
#endif
