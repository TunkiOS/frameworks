// HISegmentedView's calls over GraphiteControls' segmented control. Segments
// are numbered from 1. HISegmentedView.h says what each call does; it doesn't
// name the results for what isn't there, for which paramErr is our choice.

import GraphiteCore
import GraphiteControls
import GraphiteViews

/// The calls' results.
public enum SegmentStatus {
    /// noErr.
    public static let done: Int32 = 0
    /// paramErr.
    public static let parameter: Int32 = -50
    /// errDataNotSupported: an image of another type than the one there.
    public static let otherImageType: Int32 = -30581
}

public extension ControlContent {
    /// kHIViewContentIconRef.
    static let iconType: Int16 = 132
    /// kHIViewContentCGImageRef.
    static let imageType: Int16 = 134
}

public extension ControlModel {

    /// kHISegmentSendCmdToUserFocus.
    static let segmentCommandGoesToUserFocus: UInt32 = 1
    /// The most segments a view is given; no width shows more. Our choice.
    static let segmentLimit = 4096

    var isSegmented: Bool { custom == nil && control.kind == .segmented }

    /// A segment, nil for one there isn't or a view that has none.
    func segment(_ number: UInt32) -> Segments.Segment? {
        isSegmented ? control.segments[Int(clamping: number)] : nil
    }

    /// Changes a segment.
    func changeSegment(_ number: UInt32, _ body: (inout Segments.Segment) -> Void) -> Int32 {
        guard segment(number) != nil else { return SegmentStatus.parameter }
        control.segments.change(Int(number), body)
        return SegmentStatus.done
    }

    /// HISegmentedViewSetSegmentCount: the images of the segments that went,
    /// for the caller to release.
    func setSegmentCount(_ count: UInt32) -> [ControlContent] {
        control.segments.count = Int(min(count, UInt32(Self.segmentLimit)))
        let gone = segmentImages.keys.filter { $0 > control.segments.count }.sorted()
        return gone.compactMap { segmentImages.removeValue(forKey: $0) }
    }

    /// HISegmentedViewSetSegmentBehavior.
    func setSegmentBehavior(_ behavior: UInt32, of number: UInt32) -> Int32 {
        guard let behavior = Segments.Behavior(rawValue: behavior) else { return SegmentStatus.parameter }
        return changeSegment(number) { $0.behavior = behavior }
    }

    /// HISegmentedViewChangeSegmentAttributes.
    func changeSegmentAttributes(of number: UInt32, set: UInt32, clear: UInt32) -> Int32 {
        changeSegment(number) { $0.attributes = ($0.attributes | set) & ~clear }
    }

    /// HISegmentedViewSetSegmentValue: it leaves the other segments' values.
    func setSegmentValue(_ value: Int32, of number: UInt32) -> Int32 {
        guard segment(number) != nil else { return SegmentStatus.parameter }
        _ = control.segments.setValue(value, of: Int(number))
        return SegmentStatus.done
    }

    /// HISegmentedViewSetSegmentImage: the image takes the place of the one
    /// given back, which the caller releases. Only no image, an IconRef and a
    /// CGImageRef are for segments.
    func setSegmentImage(_ content: ControlContent?, of number: UInt32) -> (status: Int32, old: ControlContent?) {
        guard segment(number) != nil else { return (SegmentStatus.parameter, nil) }
        let old = segmentImages[Int(number)]
        guard let content, content.type != 0 else {
            segmentImages[Int(number)] = nil
            return (SegmentStatus.done, old)
        }
        guard content.type == ControlContent.iconType || content.type == ControlContent.imageType, content.address != 0 else {
            return (SegmentStatus.parameter, nil)
        }
        segmentImages[Int(number)] = content
        return (SegmentStatus.done, old)
    }

    /// HISegmentedViewCopySegmentImage: the segment's image, if it is of the
    /// type asked for.
    func segmentImage(_ number: UInt32, type: Int16) -> (status: Int32, content: ControlContent?) {
        guard segment(number) != nil else { return (SegmentStatus.parameter, nil) }
        guard let content = segmentImages[Int(number)], content.type == type else { return (SegmentStatus.otherImageType, nil) }
        return (SegmentStatus.done, content)
    }

    /// The command a click in a segment sends, and whether it starts at the
    /// user focus rather than at the view. Nil for no command.
    func segmentCommand(part: Int16) -> (command: UInt32, toUserFocus: Bool)? {
        guard part > 0, let segment = segment(UInt32(part)), segment.command != 0 else { return nil }
        return (segment.command, segment.attributes & Self.segmentCommandGoesToUserFocus != 0)
    }
}
