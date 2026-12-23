#if os(macOS)
import AppKitPrivate
import Foundation

/// What a segment holds besides its selection.
final class SegmentRecord: NSObject {
    var width: CGFloat = 0
    var image: NSImage?
    var imageScaling = NSImageScaling.scaleProportionallyDown
    var label: String?
    var menu: NSMenu?
    var toolTip: String?
    var tag = 0
    var isEnabled = true
    var showsMenuIndicator = false
    var alignment = NSTextAlignment.center
}

/// The segments of a cell and which are selected.
final class SegmentStore: NSObject {
    var selection = SegmentSelection()
    var records: [SegmentRecord] = []

    func record(_ segment: Int) -> SegmentRecord? { records.indices.contains(segment) ? records[segment] : nil }
}

// A segmented control's cell: the segments and the selection by tracking mode.

@objc @implementation
extension NSSegmentedCell {
    private var segmentStore = SegmentStore()
    private var segmentLook = NSSegmentedControl.Style.automatic
    /// The segment with the keyboard focus.
    private var segmentKey = 0

    /// Makes a segmented cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)
        applyArchivedSegments(coder)
    }

    /// Makes a cell with no segments.
    @objc override init() { super.init() }
    /// Makes a cell with no segments; the text is not shown.
    @objc(initTextCell:) override init(textCell string: String) { super.init(textCell: string) }
    /// Makes a cell with no segments; the image is not shown.
    @objc(initImageCell:) override init(imageCell image: NSImage?) { super.init(imageCell: image) }

    /// The number of segments.
    @objc var segmentCount: Int {
        get { segmentStore.records.count }
        set {
            let count = max(newValue, 0)
            if count < segmentStore.records.count { segmentStore.records.removeLast(segmentStore.records.count - count) }
            while segmentStore.records.count < count { segmentStore.records.append(SegmentRecord()) }
            segmentStore.selection.count = count
        }
    }

    /// The selected segment, or -1.
    @objc var selectedSegment: Int {
        get { segmentStore.selection.index }
        set { segmentStore.selection.select(newValue) }
    }

    /// Selects the first segment with the tag.
    @objc(selectSegmentWithTag:) func selectSegment(withTag tag: Int) -> Bool {
        guard let found = segmentStore.records.firstIndex(where: { $0.tag == tag }) else { return false }
        segmentStore.selection.select(found)
        return true
    }

    /// Applies a click on a segment as the tracking mode says.
    @nonobjc final func press(segment: Int) { segmentStore.selection.press(segment) }
    /// Ends a click, letting go of a momentary segment.
    @nonobjc final func releasePress() { segmentStore.selection.release() }
    /// The tracking mode.
    @objc var trackingMode: NSSegmentedControl.SwitchTracking {
        get { NSSegmentedControl.SwitchTracking(rawValue: UInt(segmentStore.selection.mode.rawValue)) ?? .selectOne }
        set { segmentStore.selection.setMode(SegmentSelection.Mode(rawValue: Int(newValue.rawValue)) ?? .selectOne) }
    }

    /// The look.
    @objc var segmentStyle: NSSegmentedControl.Style {
        get { segmentLook }
        set { segmentLook = newValue }
    }

    /// Sets a segment's width.
    @objc(setWidth:forSegment:) func setWidth(_ width: CGFloat, forSegment segment: Int) { segmentStore.record(segment)?.width = width }
    /// A segment's width.
    @objc(widthForSegment:) func width(forSegment segment: Int) -> CGFloat { segmentStore.record(segment)?.width ?? 0 }
    /// Sets a segment's image.
    @objc(setImage:forSegment:) func setImage(_ image: NSImage?, forSegment segment: Int) { segmentStore.record(segment)?.image = image }
    /// A segment's image.
    @objc(imageForSegment:) func image(forSegment segment: Int) -> NSImage? { segmentStore.record(segment)?.image }
    /// Sets how a segment's image is fitted.
    @objc(setImageScaling:forSegment:) func setImageScaling(_ scaling: NSImageScaling, forSegment segment: Int) { segmentStore.record(segment)?.imageScaling = scaling }
    /// How a segment's image is fitted.
    @objc(imageScalingForSegment:) func imageScaling(forSegment segment: Int) -> NSImageScaling { segmentStore.record(segment)?.imageScaling ?? .scaleProportionallyDown }
    /// Sets a segment's label.
    @objc(setLabel:forSegment:) func setLabel(_ label: String, forSegment segment: Int) { segmentStore.record(segment)?.label = label }
    /// A segment's label.
    @objc(labelForSegment:) func label(forSegment segment: Int) -> String? { segmentStore.record(segment)?.label }
    /// Selects or deselects a segment.
    @objc(setSelected:forSegment:) func setSelected(_ selected: Bool, forSegment segment: Int) { segmentStore.selection.setSelected(selected, segment: segment) }
    /// Whether a segment is selected.
    @objc(isSelectedForSegment:) func isSelected(forSegment segment: Int) -> Bool { segmentStore.selection.isSelected(segment) }
    /// Enables or disables a segment.
    @objc(setEnabled:forSegment:) func setEnabled(_ enabled: Bool, forSegment segment: Int) { segmentStore.record(segment)?.isEnabled = enabled }
    /// Whether a segment is enabled.
    @objc(isEnabledForSegment:) func isEnabled(forSegment segment: Int) -> Bool { segmentStore.record(segment)?.isEnabled ?? false }
    /// Sets a segment's menu.
    @objc(setMenu:forSegment:) func setMenu(_ menu: NSMenu?, forSegment segment: Int) { segmentStore.record(segment)?.menu = menu }
    /// A segment's menu.
    @objc(menuForSegment:) func menu(forSegment segment: Int) -> NSMenu? { segmentStore.record(segment)?.menu }
    /// Sets a segment's tool tip.
    @objc(setToolTip:forSegment:) func setToolTip(_ toolTip: String?, forSegment segment: Int) { segmentStore.record(segment)?.toolTip = toolTip }
    /// A segment's tool tip.
    @objc(toolTipForSegment:) func toolTip(forSegment segment: Int) -> String? { segmentStore.record(segment)?.toolTip }
    /// Sets a segment's tag.
    @objc(setTag:forSegment:) func setTag(_ tag: Int, forSegment segment: Int) { segmentStore.record(segment)?.tag = tag }
    /// A segment's tag.
    @objc(tagForSegment:) func tag(forSegment segment: Int) -> Int { segmentStore.record(segment)?.tag ?? 0 }

    /// The record of a segment, for the control's own settings.
    @nonobjc final func segmentRecord(_ segment: Int) -> SegmentRecord? { segmentStore.record(segment) }

    // MARK: Keyboard focus

    /// The focus goes to the next segment, round to the first.
    @objc func makeNextSegmentKey() {
        guard segmentCount > 0 else { return }
        segmentKey = (segmentKey + 1) % segmentCount
        controlView?.needsDisplay = true
    }
    /// The focus goes to the previous segment, round to the last.
    @objc func makePreviousSegmentKey() {
        guard segmentCount > 0 else { return }
        segmentKey = (segmentKey + segmentCount - 1) % segmentCount
        controlView?.needsDisplay = true
    }
    /// The segment with the focus, as a key read by the system's tools.
    @objc private var keySegment: Int { segmentKey }

    // MARK: Drawing

    /// Each segment's frame in the cell's frame.
    @nonobjc final func segmentFrames(in cellFrame: NSRect) -> [NSRect] {
        let widths = (0..<segmentCount).map { Double(width(forSegment: $0)) }
        return SegmentLayout.frames(widths: widths, in: LayoutRect(cellFrame)).map { NSRect(x: $0.minX, y: $0.minY, width: $0.width, height: $0.height) }
    }

    /// A rounded frame, the selected segments filled, dividers, then each segment's content.
    @objc(drawWithFrame:inView:) public override func draw(withFrame cellFrame: NSRect, in controlView: NSView) {
        let frames = segmentFrames(in: cellFrame)
        let outline = NSBezierPath(roundedRect: cellFrame.insetBy(dx: 0.5, dy: 0.5), xRadius: 5, yRadius: 5)
        NSColor.controlBackgroundColor.setFill()
        outline.fill()
        for (index, frame) in frames.enumerated() where isSelected(forSegment: index) {
            ((controlView as? NSSegmentedControl)?.selectedSegmentBezelColor ?? NSColor.controlAccentColor).setFill()
            NSBezierPath(roundedRect: frame.insetBy(dx: 1, dy: 1), xRadius: 4, yRadius: 4).fill()
        }
        NSColor.separatorColor.setFill()
        for frame in frames.dropFirst() { NSRectFill(NSRect(x: frame.minX, y: frame.minY + 3, width: 1, height: max(frame.height - 6, 0))) }
        NSColor.separatorColor.setStroke()
        outline.stroke()
        drawInterior(withFrame: cellFrame, in: controlView)
    }

    /// Each segment's content in its frame.
    @objc(drawInteriorWithFrame:inView:) public override func drawInterior(withFrame cellFrame: NSRect, in controlView: NSView) {
        for (index, frame) in segmentFrames(in: cellFrame).enumerated() { drawSegment(index, inFrame: frame, with: controlView) }
    }

    /// The segment's image, then its label, placed as its alignment says; a disabled segment is drawn faded.
    @objc(drawSegment:inFrame:withView:) func drawSegment(_ segment: Int, inFrame frame: NSRect, with controlView: NSView) {
        guard let record = segmentStore.record(segment) else { return }
        let enabled = record.isEnabled && isEnabled
        let selected = isSelected(forSegment: segment)
        let color = !enabled ? NSColor.disabledControlTextColor : (selected ? NSColor.alternateSelectedControlTextColor : NSColor.controlTextColor)
        let attributes: [NSAttributedString.Key: Any] = [.font: font ?? NSFont.systemFont(ofSize: NSFont.systemFontSize), .foregroundColor: color]
        let label = record.label.map { NSAttributedString(string: $0, attributes: attributes) }
        let labelSize = label?.size() ?? .zero
        var imageSize = record.image?.size ?? .zero
        let inner = frame.insetBy(dx: 6, dy: 2)
        if imageSize.height > inner.height, imageSize.height > 0 {
            imageSize = NSSize(width: imageSize.width * inner.height / imageSize.height, height: inner.height)
        }
        let gap: CGFloat = record.image != nil && label != nil ? 4 : 0
        let total = imageSize.width + gap + labelSize.width
        var x: CGFloat
        switch record.alignment {
        case .left: x = inner.minX
        case .right: x = inner.maxX - total
        default: x = inner.midX - total / 2
        }
        if let image = record.image {
            image.draw(in: NSRect(x: x, y: inner.midY - imageSize.height / 2, width: imageSize.width, height: imageSize.height),
                       from: .zero, operation: .sourceOver, fraction: enabled ? 1 : 0.5, respectFlipped: true, hints: nil)
            x += imageSize.width + gap
        }
        label?.draw(at: NSPoint(x: x, y: inner.midY - labelSize.height / 2))
        if record.showsMenuIndicator && record.menu != nil {
            color.setFill()
            let tip = NSBezierPath()
            tip.move(to: NSPoint(x: frame.maxX - 9, y: frame.midY - 1))
            tip.line(to: NSPoint(x: frame.maxX - 3, y: frame.midY - 1))
            tip.line(to: NSPoint(x: frame.maxX - 6, y: frame.midY + 2))
            tip.close()
            tip.fill()
        }
    }

    /// Segment content is drawn on the plain background.
    /// QUIRK: every segment answers the normal style, selected or not; observed on macOS 27.0.1, pinned by ControlFillTests.
    @objc(interiorBackgroundStyleForSegment:) func interiorBackgroundStyle(forSegment segment: Int) -> NSView.BackgroundStyle { .normal }

    /// Writes what `init(coder:)` reads.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        writeSegmentedCellState(coder)
    }
}
#endif
