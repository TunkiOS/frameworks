#if os(macOS)
import AppKitPrivate
import Foundation

// A segmented control forwards everything to its segmented cell.

@objc @implementation
extension NSSegmentedControl {
    private var segmentedCell: NSSegmentedCell? { cell as? NSSegmentedCell }
    /// The segment the mouse went down in, while it is down.
    @nonobjc private final var trackedSegment: Int?

    /// A control with a text segment for each label.
    @objc(segmentedControlWithLabels:trackingMode:target:action:) class func segmentedControl(labels: [String], trackingMode: NSSegmentedControl.SwitchTracking, target: Any?, action: Selector?) -> NSSegmentedControl {
        let control = NSSegmentedControl(frame: .zero)
        control.segmentCount = labels.count
        for (index, label) in labels.enumerated() { control.setLabel(label, forSegment: index) }
        control.trackingMode = trackingMode
        control.target = target as AnyObject?
        control.action = action
        return control
    }

    /// A control with an image segment for each image.
    @objc(segmentedControlWithImages:trackingMode:target:action:) class func segmentedControl(images: [NSImage], trackingMode: NSSegmentedControl.SwitchTracking, target: Any?, action: Selector?) -> NSSegmentedControl {
        let control = NSSegmentedControl(frame: .zero)
        control.segmentCount = images.count
        for (index, image) in images.enumerated() { control.setImage(image, forSegment: index) }
        control.trackingMode = trackingMode
        control.target = target as AnyObject?
        control.action = action
        return control
    }

    /// The number of segments.
    @objc var segmentCount: Int {
        get { segmentedCell?.segmentCount ?? 0 }
        set { segmentedCell?.segmentCount = newValue; needsDisplay = true }
    }
    /// The selected segment.
    @objc var selectedSegment: Int {
        get { segmentedCell?.selectedSegment ?? -1 }
        set { segmentedCell?.selectedSegment = newValue; needsDisplay = true }
    }
    /// The same as the selected segment.
    @objc var indexOfSelectedItem: Int { selectedSegment }
    /// Selects the first segment with the tag.
    @objc(selectSegmentWithTag:) func selectSegment(withTag tag: Int) -> Bool {
        let found = segmentedCell?.selectSegment(withTag: tag) ?? false
        needsDisplay = true
        return found
    }
    /// The tracking mode.
    @objc var trackingMode: NSSegmentedControl.SwitchTracking {
        get { segmentedCell?.trackingMode ?? .selectOne }
        set { segmentedCell?.trackingMode = newValue; needsDisplay = true }
    }
    /// The look.
    @objc var segmentStyle: NSSegmentedControl.Style {
        get { segmentedCell?.segmentStyle ?? .automatic }
        set { segmentedCell?.segmentStyle = newValue; needsDisplay = true }
    }
    /// Sets a segment's width.
    @objc(setWidth:forSegment:) func setWidth(_ width: CGFloat, forSegment segment: Int) { segmentedCell?.setWidth(width, forSegment: segment); needsDisplay = true }
    /// A segment's width.
    @objc(widthForSegment:) func width(forSegment segment: Int) -> CGFloat { segmentedCell?.width(forSegment: segment) ?? 0 }
    /// Sets a segment's image.
    @objc(setImage:forSegment:) func setImage(_ image: NSImage?, forSegment segment: Int) { segmentedCell?.setImage(image, forSegment: segment); needsDisplay = true }
    /// A segment's image.
    @objc(imageForSegment:) func image(forSegment segment: Int) -> NSImage? { segmentedCell?.image(forSegment: segment) }
    /// Sets how a segment's image is fitted.
    @objc(setImageScaling:forSegment:) func setImageScaling(_ scaling: NSImageScaling, forSegment segment: Int) { segmentedCell?.setImageScaling(scaling, forSegment: segment) }
    /// How a segment's image is fitted.
    @objc(imageScalingForSegment:) func imageScaling(forSegment segment: Int) -> NSImageScaling { segmentedCell?.imageScaling(forSegment: segment) ?? .scaleProportionallyDown }
    /// Sets a segment's label.
    @objc(setLabel:forSegment:) func setLabel(_ label: String, forSegment segment: Int) { segmentedCell?.setLabel(label, forSegment: segment); needsDisplay = true }
    /// A segment's label.
    @objc(labelForSegment:) func label(forSegment segment: Int) -> String? { segmentedCell?.label(forSegment: segment) }
    /// Sets a segment's menu.
    @objc(setMenu:forSegment:) func setMenu(_ menu: NSMenu?, forSegment segment: Int) { segmentedCell?.setMenu(menu, forSegment: segment) }
    /// A segment's menu.
    @objc(menuForSegment:) func menu(forSegment segment: Int) -> NSMenu? { segmentedCell?.menu(forSegment: segment) }
    /// Selects or deselects a segment.
    @objc(setSelected:forSegment:) func setSelected(_ selected: Bool, forSegment segment: Int) { segmentedCell?.setSelected(selected, forSegment: segment); needsDisplay = true }
    /// Whether a segment is selected.
    @objc(isSelectedForSegment:) func isSelected(forSegment segment: Int) -> Bool { segmentedCell?.isSelected(forSegment: segment) ?? false }
    /// Enables or disables a segment.
    @objc(setEnabled:forSegment:) func setEnabled(_ enabled: Bool, forSegment segment: Int) { segmentedCell?.setEnabled(enabled, forSegment: segment); needsDisplay = true }
    /// Whether a segment is enabled.
    @objc(isEnabledForSegment:) func isEnabled(forSegment segment: Int) -> Bool { segmentedCell?.isEnabled(forSegment: segment) ?? false }
    /// Sets a segment's tool tip.
    @objc(setToolTip:forSegment:) func setToolTip(_ toolTip: String?, forSegment segment: Int) { segmentedCell?.setToolTip(toolTip, forSegment: segment) }
    /// A segment's tool tip.
    @objc(toolTipForSegment:) func toolTip(forSegment segment: Int) -> String? { segmentedCell?.toolTip(forSegment: segment) }
    /// Sets a segment's tag.
    @objc(setTag:forSegment:) func setTag(_ tag: Int, forSegment segment: Int) { segmentedCell?.setTag(tag, forSegment: segment) }
    /// A segment's tag.
    @objc(tagForSegment:) func tag(forSegment segment: Int) -> Int { segmentedCell?.tag(forSegment: segment) ?? 0 }
    // MARK: Mouse

    /// The segment under a point in the control, if it is one the user can press.
    @nonobjc private final func pressableSegment(at point: NSPoint) -> Int? {
        guard let cell = segmentedCell else { return nil }
        let widths = (0..<cell.segmentCount).map { Double(cell.width(forSegment: $0)) }
        guard let index = SegmentLayout.segment(at: Double(point.x), y: Double(point.y), widths: widths, in: LayoutRect(bounds)),
              cell.isEnabled(forSegment: index) else { return nil }
        return index
    }

    /// Notes the segment the mouse went down in and shows the control pressed.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        guard isEnabled, let index = pressableSegment(at: convert(event.locationInWindow, from: nil)) else {
            super.mouseDown(with: event)
            return
        }
        trackedSegment = index
        isHighlighted = true
    }

    /// Following the mouse changes nothing until it comes up.
    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {
        if trackedSegment == nil { super.mouseDragged(with: event) }
    }

    /// The release applies the click to the segment the mouse went down in and sends the action; a momentary control lets the segment go afterwards.
    /// QUIRK: the segment pressed counts wherever the mouse comes up, over another segment, beside or above the control; observed on macOS 27.0.1 by clicking an NSSegmentedControl, pinned by SegmentTests.
    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) {
        guard let pressed = trackedSegment, let cell = segmentedCell else {
            super.mouseUp(with: event)
            return
        }
        trackedSegment = nil
        isHighlighted = false
        cell.press(segment: pressed)
        needsDisplay = true
        _ = sendAction(action, to: target)
        cell.releasePress()
    }
}
#endif
