import UIKitPrivate
import Foundation
import CoreGraphics

@objc @implementation
extension UISegmentedControl {
    @nonobjc final let segmentRecord = SegmentRecord()

    /// Reads the SegmentedControl's values from an archive, on top of the view's own.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        decodeSegmentedControl(from: coder)
    }

    /// Writes the SegmentedControl's values after the view's own.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        encodeSegmentedControl(to: coder)
    }

    /// Makes a control with no segments at a frame.
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isOpaque = false
        clipsToBounds = true
    }

    /// QUIRK: the control's alignment rectangle leaves out its lowest point; observed on Mac Catalyst 27.0, pinned by
    /// runControlDefaultTests.
    @objc public override var alignmentRectInsets: UIEdgeInsets { UIEdgeInsets(top: 0, left: 0, bottom: 1, right: 0) }

    /// Makes a control with a segment for each string or image, sized to fit them.
    /// QUIRK: the control is as wide as its segments need and 32 points high; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    @objc(initWithItems:) init(items: [Any]?) {
        super.init(frame: .zero)
        isOpaque = false
        clipsToBounds = true
        for item in items ?? [] {
            var segment = SegmentItem()
            if let image = item as? UIImage { segment.image = image } else if let title = item as? String { segment.title = title }
            segmentRecord.segments.append(segment)
        }
        frame = CGRect(origin: .zero, size: sizeThatFits(.zero))
    }

    /// Makes a control at a frame with a segment for each action.
    @objc(initWithFrame:actions:) convenience init(frame: CGRect, actions: [UIAction]) {
        self.init(frame: frame)
        for action in actions { segmentRecord.segments.append(SegmentItem(action: action)) }
    }

    // MARK: Segments

    /// Inserts a segment for an action.
    @objc(insertSegmentWithAction:atIndex:animated:) func insertSegment(action: UIAction, at segment: UInt, animated: Bool) {
        let segment = Int(clamping: segment)
        insert(SegmentItem(action: action), at: segment)
    }

    /// Replaces a segment with one for an action.
    @objc(setAction:forSegmentAtIndex:) func setAction(_ action: UIAction, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment, resizes: true) { $0 = SegmentItem(action: action) }
    }

    /// The action of a segment.
    @objc(actionForSegmentAtIndex:) func actionForSegment(at segment: UInt) -> UIAction? {
        let segment = Int(clamping: segment)
        return segmentRecord.segments.indices.contains(segment) ? segmentRecord.segments[segment].action : nil
    }

    /// The segment of an action identifier.
    /// QUIRK: an identifier no segment has gives NSNotFound; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    @objc(segmentIndexForActionIdentifier:) func segmentIndex(identifiedBy actionIdentifier: UIAction.Identifier) -> Int {
        segmentRecord.segments.firstIndex { $0.action?.identifier == actionIdentifier } ?? NSNotFound
    }

    /// Whether selection lasts only while touched.
    @objc(momentary) var isMomentary: Bool {
        @objc(isMomentary) get { segmentRecord.momentary }
        set { segmentRecord.momentary = newValue }
    }

    /// The number of segments.
    @objc var numberOfSegments: UInt { UInt(segmentRecord.segments.count) }

    /// Whether segments are as wide as their content.
    @objc var apportionsSegmentWidthsByContent: Bool {
        get { segmentRecord.apportions }
        set { segmentRecord.apportions = newValue; invalidateIntrinsicContentSize(); setNeedsDisplay() }
    }

    /// Inserts a titled segment.
    @objc(insertSegmentWithTitle:atIndex:animated:) func insertSegment(withTitle title: String?, at segment: UInt, animated: Bool) {
        let segment = Int(clamping: segment)
        var new = SegmentItem()
        new.title = title
        insert(new, at: segment)
    }

    /// Inserts a segment with an image.
    @objc(insertSegmentWithImage:atIndex:animated:) func insertSegment(with image: UIImage?, at segment: UInt, animated: Bool) {
        let segment = Int(clamping: segment)
        var new = SegmentItem()
        new.image = image
        insert(new, at: segment)
    }

    /// Removes a segment; past the end, the last.
    @objc(removeSegmentAtIndex:animated:) func removeSegment(at segment: UInt, animated: Bool) {
        let segment = Int(clamping: segment)
        let count = segmentRecord.segments.count
        guard count > 0 else { return }
        let index = min(SegmentGeometry.clamp(segment, count: count), count - 1)
        segmentRecord.segments.remove(at: index)
        segmentRecord.selected = SegmentGeometry.selection(segmentRecord.selected, afterRemovingAt: index)
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// Removes every segment.
    @objc func removeAllSegments() {
        segmentRecord.segments.removeAll()
        segmentRecord.selected = -1
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// Sets a segment's title, dropping its image.
    @objc(setTitle:forSegmentAtIndex:) func setTitle(_ title: String?, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment, resizes: true) { $0.title = title; $0.image = nil }
    }

    /// A segment's title.
    /// QUIRK: an index past the end raises NSRangeException; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    @objc(titleForSegmentAtIndex:) func titleForSegment(at segment: UInt) -> String? {
        let segment = Int(clamping: segment)
        return checked(segment).title
    }

    /// Sets a segment's image, dropping its title.
    /// QUIRK: a segment shows a title or an image, and setting one drops the other; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    @objc(setImage:forSegmentAtIndex:) func setImage(_ image: UIImage?, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment, resizes: true) { $0.image = image; $0.title = nil }
    }

    /// A segment's image.
    @objc(imageForSegmentAtIndex:) func imageForSegment(at segment: UInt) -> UIImage? {
        let segment = Int(clamping: segment)
        return checked(segment).image
    }

    /// Sets a segment's own width, kept as given.
    @objc(setWidth:forSegmentAtIndex:) func setWidth(_ width: CGFloat, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment, resizes: true) { $0.width = width }
    }

    /// A segment's own width; 0 when it has none.
    @objc(widthForSegmentAtIndex:) func widthForSegment(at segment: UInt) -> CGFloat {
        let segment = Int(clamping: segment)
        return segmentRecord.segments.indices.contains(segment) ? segmentRecord.segments[segment].width : 0
    }

    /// Sets how far a segment's content is moved.
    @objc(setContentOffset:forSegmentAtIndex:) func setContentOffset(_ offset: CGSize, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment) { $0.offset = offset }
    }

    /// How far a segment's content is moved.
    @objc(contentOffsetForSegmentAtIndex:) func contentOffsetForSegment(at segment: UInt) -> CGSize {
        let segment = Int(clamping: segment)
        return segmentRecord.segments.indices.contains(segment) ? segmentRecord.segments[segment].offset : .zero
    }

    /// Enables or disables a segment.
    @objc(setEnabled:forSegmentAtIndex:) func setEnabled(_ enabled: Bool, forSegmentAt segment: UInt) {
        let segment = Int(clamping: segment)
        update(segment) { $0.enabled = enabled }
    }

    /// Whether a segment is enabled.
    @objc(isEnabledForSegmentAtIndex:) func isEnabledForSegment(at segment: UInt) -> Bool {
        let segment = Int(clamping: segment)
        return segmentRecord.segments.indices.contains(segment) ? segmentRecord.segments[segment].enabled : false
    }

    /// The selected segment, without sending value changed.
    /// QUIRK: an index past the last segment is ignored, while a negative one is kept as given; setting it sends no event; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    @objc var selectedSegmentIndex: Int {
        get { segmentRecord.selected }
        set {
            guard newValue < segmentRecord.segments.count else { return }
            segmentRecord.selected = newValue
            setNeedsDisplay()
        }
    }

    /// The selected segment's color.
    @objc var selectedSegmentTintColor: UIColor? {
        get { segmentRecord.selectedTint }
        set { segmentRecord.selectedTint = newValue; setNeedsDisplay() }
    }

    /// Sets the background image of a state at a bar metrics. Those of the default metrics are drawn, in place of the track
    /// and the raised segment.
    @objc(setBackgroundImage:forState:barMetrics:) func setBackgroundImage(_ backgroundImage: UIImage?, for state: UIControl.State, barMetrics: UIBarMetrics) {
        segmentRecord.appearanceImages["\(state.rawValue).\(barMetrics.rawValue)"] = backgroundImage
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// The background image of a state at a bar metrics.
    @objc(backgroundImageForState:barMetrics:) func backgroundImage(for state: UIControl.State, barMetrics: UIBarMetrics) -> UIImage? {
        segmentRecord.appearanceImages["\(state.rawValue).\(barMetrics.rawValue)"]
    }

    /// Sets the divider image between segments in two states at a bar metrics. Those of the default metrics are drawn, and
    /// the segments leave them room.
    @objc(setDividerImage:forLeftSegmentState:rightSegmentState:barMetrics:) func setDividerImage(_ dividerImage: UIImage?, forLeftSegmentState leftState: UIControl.State, rightSegmentState rightState: UIControl.State, barMetrics: UIBarMetrics) {
        segmentRecord.appearanceImages["\(leftState.rawValue)|\(rightState.rawValue).\(barMetrics.rawValue)"] = dividerImage
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// The divider image between segments in two states at a bar metrics.
    @objc(dividerImageForLeftSegmentState:rightSegmentState:barMetrics:) func dividerImage(forLeftSegmentState leftState: UIControl.State, rightSegmentState rightState: UIControl.State, barMetrics: UIBarMetrics) -> UIImage? {
        segmentRecord.appearanceImages["\(leftState.rawValue)|\(rightState.rawValue).\(barMetrics.rawValue)"]
    }

    /// Sets how far the content of a kind of segment moves at a bar metrics. An adjustment for any
    /// kind counts where the segment's own kind has none.
    @objc(setContentPositionAdjustment:forSegmentType:barMetrics:) func setContentPositionAdjustment(_ adjustment: UIOffset, forSegmentType leftCenterRightOrAlone: UISegmentedControl.Segment, barMetrics: UIBarMetrics) {
        segmentRecord.positionAdjustments["\(leftCenterRightOrAlone.rawValue).\(barMetrics.rawValue)"] = adjustment
        setNeedsDisplay()
    }

    /// How far the content of a kind of segment moves at a bar metrics; none unless set.
    @objc(contentPositionAdjustmentForSegmentType:barMetrics:) func contentPositionAdjustment(forSegmentType leftCenterRightOrAlone: UISegmentedControl.Segment, barMetrics: UIBarMetrics) -> UIOffset {
        segmentRecord.positionAdjustments["\(leftCenterRightOrAlone.rawValue).\(barMetrics.rawValue)"] ?? .zero
    }

    /// Sets the title attributes of a state.
    @objc(setTitleTextAttributes:forState:) func setTitleTextAttributes(_ attributes: [NSAttributedString.Key: Any]?, for state: UIControl.State) {
        segmentRecord.attributes.set(attributes.map { $0 as NSDictionary }, for: state.rawValue)
        setNeedsDisplay()
    }

    /// The title attributes of a state.
    @objc(titleTextAttributesForState:) func titleTextAttributes(for state: UIControl.State) -> [NSAttributedString.Key: Any]? {
        segmentRecord.attributes.value(for: state.rawValue) as? [NSAttributedString.Key: Any]
    }

    // MARK: Size

    /// The size of the segments with the segmented control's height, or that of its background image.
    @objc(sizeThatFits:) public override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: CGFloat(segmentRecord.fittingWidth()), height: segmentRecord.backgroundHeight ?? CGFloat(SegmentGeometry.height))
    }

    /// The width the segments need, or none without segments, and a point less than the fitting height.
    /// QUIRK: the intrinsic height is 31 points, one less than the fitting height, and the width is -1 without segments; observed on Mac Catalyst 27.0, pinned by runSegmentedControlTests.
    /// QUIRK: with a background image the height is the image's, even one lower than the control's own; observed with images
    /// of 20 points on Mac Catalyst 27.0, pinned by runSegmentImageTests in Tests/SegmentedAppearanceTests.swift.
    @objc public override var intrinsicContentSize: CGSize {
        let width = segmentRecord.segments.isEmpty ? -1 : CGFloat(segmentRecord.fittingWidth())
        return CGSize(width: width, height: segmentRecord.backgroundHeight ?? CGFloat(SegmentGeometry.height) - 1)
    }

    // MARK: Tracking

    /// A touch on an enabled segment highlights it; a momentary control selects it for the touch.
    @objc(beginTrackingWithTouch:withEvent:) public override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        guard let index = segment(at: touch.location(in: self)), segmentRecord.segments[index].enabled else { return false }
        segmentRecord.touched = index
        setNeedsDisplay()
        return true
    }

    /// A touch that lifts over the segment it began on selects it, sends value changed and runs its action.
    @objc(endTrackingWithTouch:withEvent:) public override func endTracking(_ touch: UITouch?, with event: UIEvent?) {
        defer { segmentRecord.touched = nil; setNeedsDisplay() }
        guard let index = segmentRecord.touched, let touch, segment(at: touch.location(in: self)) == index else { return }
        choose(index)
    }

    /// A cancelled touch selects nothing.
    @objc(cancelTrackingWithEvent:) public override func cancelTracking(with event: UIEvent?) {
        segmentRecord.touched = nil
        setNeedsDisplay()
    }

    // MARK: Drawing

    /// A rounded track with the selected segment raised, dividers and centered titles and images; the program's background and
    /// divider images take the place of the track, the raised segment and the lines.
    @objc(drawRect:) public override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        let widths = segmentRecord.widths(totalWidth: Double(bounds.width))
        let count = segmentRecord.segments.count
        let hasBackground = segmentRecord.backgroundHeight != nil
        if !hasBackground { ControlDrawing.fill(bounds, radius: 8, color: ControlDrawing.track, in: ctx) }
        for index in widths.indices {
            let frame = segmentRect(index, widths: widths)
            let selected = index == segmentRecord.selected || index == segmentRecord.touched
            // QUIRK: the divider image is the one set for the very states of the segments on its sides, and where none was set
            // for them the room stays empty; observed on Mac Catalyst 27.0, pinned by runSegmentImageTests.
            // The segment before this one is on its right from right to left.
            let edge = runsRightToLeft ? frame.maxX : frame.minX
            if index > 0, segmentRecord.dividerWidth > 0 {
                let place = CGRect(x: runsRightToLeft ? edge : edge - CGFloat(segmentRecord.dividerWidth), y: frame.minY,
                                   width: CGFloat(segmentRecord.dividerWidth), height: frame.height)
                let (left, right) = runsRightToLeft ? (index, index - 1) : (index - 1, index)
                dividerImage(forLeftSegmentState: segmentState(left), rightSegmentState: segmentState(right), barMetrics: .default)?.draw(in: place)
            }
            if hasBackground {
                (backgroundImage(for: segmentState(index), barMetrics: .default) ?? backgroundImage(for: .normal, barMetrics: .default))?.draw(in: frame)
            } else if selected {
                ControlDrawing.fill(frame.insetBy(dx: 2, dy: 2), radius: 7, color: segmentRecord.selectedTint ?? ControlDrawing.knob, in: ctx)
            } else if index > 0, index - 1 != segmentRecord.selected, segmentRecord.dividerWidth == 0 {
                ctx.setFillColor(ControlDrawing.secondary.withAlphaComponent(0.3).cgColor)
                ctx.fill(CGRect(x: edge - 0.5, y: frame.minY + 8, width: 1, height: max(frame.height - 16, 0)))
            }
            let segment = segmentRecord.segments[index]
            let enabled = isEnabled && segment.enabled
            let moved = segmentRecord.positionAdjustment(of: index, count: count)
            let center = CGPoint(x: frame.midX + segment.offset.width + moved.horizontal, y: frame.midY + segment.offset.height + moved.vertical)
            if let image = segment.image {
                let size = image.size
                image.draw(in: CGRect(x: center.x - size.width / 2, y: center.y - size.height / 2, width: size.width, height: size.height),
                           blendMode: .normal, alpha: enabled ? 1 : 0.4)
            } else if let title = segment.title {
                let text = NSAttributedString(string: title, attributes: titleAttributes(selected: selected, enabled: enabled))
                let size = text.size()
                text.draw(at: CGPoint(x: center.x - size.width / 2, y: center.y - size.height / 2))
            }
        }
    }

    // MARK: Helpers

    /// Inserts a segment, clamping the index and moving the selection along.
    @nonobjc final func insert(_ segment: SegmentItem, at index: Int) {
        let place = SegmentGeometry.clamp(index, count: segmentRecord.segments.count)
        segmentRecord.segments.insert(segment, at: place)
        segmentRecord.selected = SegmentGeometry.selection(segmentRecord.selected, afterInsertingAt: place)
        invalidateIntrinsicContentSize()
        setNeedsDisplay()
    }

    /// Changes a segment in place, if it exists; a change to what the segment shows or to its width resizes the control.
    @nonobjc final func update(_ index: Int, resizes: Bool = false, _ change: (inout SegmentItem) -> Void) {
        guard segmentRecord.segments.indices.contains(index) else { return }
        change(&segmentRecord.segments[index])
        if resizes { invalidateIntrinsicContentSize() }
        setNeedsDisplay()
    }

    /// A segment, raising NSRangeException past the end.
    @nonobjc final func checked(_ index: Int) -> SegmentItem {
        guard segmentRecord.segments.indices.contains(index) else {
            NSException(name: .rangeException, reason: "UISegmentedControl: segment index \(index) beyond bounds [0 .. \(segmentRecord.segments.count - 1)]", userInfo: nil).raise()
            return SegmentItem()
        }
        return segmentRecord.segments[index]
    }

    /// The segment under a point.
    @nonobjc final func segment(at point: CGPoint) -> Int? {
        guard point.y >= bounds.minY, point.y < bounds.maxY else { return nil }
        return SegmentGeometry.segment(atX: Double(runsRightToLeft ? bounds.maxX - point.x : point.x - bounds.minX), widths: segmentRecord.widths(totalWidth: Double(bounds.width)),
                                       divider: segmentRecord.dividerWidth)
    }

    /// A segment's rectangle.
    @nonobjc final func segmentRect(_ index: Int, widths: [Double]) -> CGRect {
        let offset = CGFloat(SegmentGeometry.offset(of: index, widths: widths, divider: segmentRecord.dividerWidth)), width = CGFloat(widths[index])
        return CGRect(x: runsRightToLeft ? bounds.maxX - offset - width : bounds.minX + offset, y: bounds.minY, width: width, height: bounds.height)
    }

    /// What a tap on a segment does: selects it, sends value changed and runs its action. A disabled one does nothing.
    @nonobjc final func choose(_ index: Int) {
        guard isEnabled, segmentRecord.segments.indices.contains(index), segmentRecord.segments[index].enabled else { return }
        if !segmentRecord.momentary { segmentRecord.selected = index }
        setNeedsDisplay()
        sendActions(for: .valueChanged)
        guard segmentRecord.segments.indices.contains(index), let action = segmentRecord.segments[index].action else { return }
        action.perform(sender: self)
    }

    /// The state a segment is drawn in.
    @nonobjc final func segmentState(_ index: Int) -> UIControl.State {
        if !isEnabled || !segmentRecord.segments[index].enabled { return .disabled }
        if index == segmentRecord.selected { return .selected }
        return index == segmentRecord.touched ? .highlighted : .normal
    }

    /// The title attributes for a segment's state, over the default font and color.
    @nonobjc final func titleAttributes(selected: Bool, enabled: Bool) -> [NSAttributedString.Key: Any] {
        var state = UIControl.State.normal.rawValue
        if selected { state |= UIControl.State.selected.rawValue }
        if !enabled { state |= UIControl.State.disabled.rawValue }
        var attributes: [NSAttributedString.Key: Any] = [.font: SegmentRecord.font,
                                                         .foregroundColor: ControlDrawing.dimmed(UIColor.black, enabled: enabled)]
        for (key, value) in titleTextAttributes(for: UIControl.State(rawValue: state)) ?? [:] { attributes[key] = value }
        return attributes
    }
}

/// One segment's values.
struct SegmentItem {
    var title: String?
    var image: UIImage?
    var width: CGFloat = 0
    var offset = CGSize.zero
    var enabled = true
    var action: UIAction?

    init() {}

    /// A segment that shows an action's image, or its title when it has none.
    init(action: UIAction) {
        self.action = action
        if let image = action.image { self.image = image } else { title = action.title }
    }
}

/// A segmented control's values.
final class SegmentRecord {
    /// The title font.
    static var font: UIFont { UIFont.systemFont(ofSize: 13) }

    var segments: [SegmentItem] = []
    var appearanceImages: [String: UIImage] = [:]
    var positionAdjustments: [String: UIOffset] = [:]
    var selected = -1
    var touched: Int?
    var momentary = false
    var apportions = false
    /// The interaction that selects a segment under a drag, while the control is spring-loaded.
    var springLoading: UISpringLoadedInteraction?
    var selectedTint: UIColor?
    var attributes = StateValueTable<NSDictionary>(fallback: .normal)

    /// The width each segment's content asks for.
    func naturalWidths() -> [Double] {
        segments.map { segment in
            let content: Double
            if let image = segment.image {
                content = Double(image.size.width)
            } else if let title = segment.title {
                content = Double(NSAttributedString(string: title, attributes: [.font: SegmentRecord.font]).size().width)
            } else {
                content = 0
            }
            return SegmentGeometry.naturalWidth(contentWidth: content)
        }
    }

    /// The width that fits the segments and the dividers between them.
    func fittingWidth() -> Double {
        SegmentGeometry.fittingWidth(natural: naturalWidths(), fixed: segments.map { Double($0.width) }, apportions: apportions)
            + SegmentGeometry.dividers(dividerWidth, count: segments.count)
    }

    /// The height of the background images for the default metrics, or nil without any.
    var backgroundHeight: CGFloat? { defaultImages(divider: false).map(\.size.height).max() }

    /// The room between two segments: the width of the divider images for the default metrics.
    var dividerWidth: Double { defaultImages(divider: true).map { Double($0.size.width) }.max() ?? 0 }

    private func defaultImages(divider: Bool) -> [UIImage] {
        appearanceImages.filter { $0.key.hasSuffix(".\(UIBarMetrics.default.rawValue)") && $0.key.contains("|") == divider }.map(\.value)
    }

    /// How far a segment's content is moved for its kind, at the default metrics.
    func positionAdjustment(of index: Int, count: Int) -> UIOffset {
        let kinds = [SegmentGeometry.kind(of: index, count: count), 0]
        return kinds.lazy.compactMap { self.positionAdjustments["\($0).\(UIBarMetrics.default.rawValue)"] }.first ?? .zero
    }

    /// The segments' widths in a control of a width.
    func widths(totalWidth: Double) -> [Double] {
        SegmentGeometry.widths(natural: naturalWidths(), fixed: segments.map { Double($0.width) }, apportions: apportions,
                               totalWidth: totalWidth - SegmentGeometry.dividers(dividerWidth, count: segments.count))
    }
}
