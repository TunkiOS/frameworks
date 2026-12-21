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

    /// Makes a segmented cell from an archive.
    @objc(initWithCoder:) public required init(coder: NSCoder) { super.init(coder: coder) }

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
}
#endif
