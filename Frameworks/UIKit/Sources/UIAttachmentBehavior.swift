import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIAttachmentBehavior {
    @nonobjc final let attachmentRecord = AttachmentRecord()

    /// Ties an item's centre to an anchor.
    @objc(initWithItem:attachedToAnchor:) convenience init(item: any UIDynamicItem, attachedToAnchor point: CGPoint) {
        self.init(item: item, offsetFromCenter: .zero, attachedToAnchor: point)
    }

    /// QUIRK: the length reads 0 until the attachment joins an animator,
    /// which measures it then, unless it was set; observed on Mac Catalyst
    /// 27.0, pinned by runDynamicsTests.
    @objc(initWithItem:offsetFromCenter:attachedToAnchor:) init(item: any UIDynamicItem, offsetFromCenter offset: UIOffset, attachedToAnchor point: CGPoint) {
        attachmentRecord.offsets = [offset]
        attachmentRecord.anchor = point
        super.init()
        behaviorRecord.items = [item]
    }

    /// Ties two items' centres.
    @objc(initWithItem:attachedToItem:) convenience init(item item1: any UIDynamicItem, attachedTo item2: any UIDynamicItem) {
        self.init(item: item1, offsetFromCenter: .zero, attachedTo: item2, offsetFromCenter: .zero)
    }

    /// Ties points of two items.
    @objc(initWithItem:offsetFromCenter:attachedToItem:offsetFromCenter:) init(item item1: any UIDynamicItem, offsetFromCenter offset1: UIOffset, attachedTo item2: any UIDynamicItem, offsetFromCenter offset2: UIOffset) {
        attachmentRecord.offsets = [offset1, offset2]
        attachmentRecord.style = .items
        super.init()
        behaviorRecord.items = [item1, item2]
    }

    /// Raises: an attachment needs an item.
    ///
    /// QUIRK: the exception is NSInvalidArgumentException, as a snap's is;
    /// observed on Mac Catalyst 27.0, pinned by runRefusedInitTests.
    @objc override init() {
        refuseInit(Self.self, "Give it an item and an anchor, or two items.", .invalidArgumentException)
    }

    /// QUIRK: the item and what it is tied to follow the brackets; observed
    /// on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc public override var description: String {
        let list = behaviorRecord.items.map { "\($0)" }
        let other = list.count > 1 ? list[1] : __NSStringFromCGPoint(attachmentRecord.anchor)
        return "\(namedAddress) \(list.first ?? "(null)") <- D -> \(other)"
    }

    /// The items.
    @objc var items: [any UIDynamicItem] { behaviorRecord.items }

    /// Anchor or items.
    @objc var attachedBehaviorType: UIAttachmentBehavior.AttachmentType {
        behaviorRecord.items.count > 1 ? .items : .anchor
    }

    /// The anchor.
    @objc var anchorPoint: CGPoint {
        get { attachmentRecord.anchor }
        set { attachmentRecord.anchor = newValue; changed() }
    }

    /// The distance kept.
    @objc var length: CGFloat {
        get { attachmentRecord.length }
        set { attachmentRecord.length = newValue; attachmentRecord.lengthSet = true; changed() }
    }

    /// The damping ratio.
    @objc var damping: CGFloat {
        get { attachmentRecord.damping }
        set { attachmentRecord.damping = newValue; changed() }
    }

    /// The frequency.
    @objc var frequency: CGFloat {
        get { attachmentRecord.frequency }
        set { attachmentRecord.frequency = newValue; changed() }
    }

    /// How much a pin resists turning.
    @objc var frictionTorque: CGFloat {
        get { attachmentRecord.frictionTorque }
        set { attachmentRecord.frictionTorque = newValue; changed() }
    }

    /// How far a slide may go.
    @objc var attachmentRange: UIFloatRange {
        get { attachmentRecord.range }
        set { attachmentRecord.range = newValue; changed() }
    }

    /// Sets the kind of a tie made by a class factory.
    @objc(_compatSetStyle:axis:anchor:) private func setStyle(_ style: Int, axis: CGVector, anchor: CGPoint) {
        attachmentRecord.style = AttachmentRecord.Style(rawValue: style) ?? .items
        attachmentRecord.axis = axis
        attachmentRecord.anchor = anchor
        if attachmentRecord.style == .sliding { attachmentRecord.range = UIFloatRange(minimum: -.infinity, maximum: .infinity) }
        if attachmentRecord.style == .limit {
            attachmentRecord.length = attachmentRecord.measuredLength(of: behaviorRecord.items)
            attachmentRecord.lengthSet = true
        }
        if attachmentRecord.style == .fixed || attachmentRecord.style == .pin { attachmentRecord.lengthSet = true }
    }

    /// Measures the length from where the items are, unless it was set.
    @nonobjc final func measureLengthIfUnset() {
        guard !attachmentRecord.lengthSet else { return }
        attachmentRecord.length = attachmentRecord.measuredLength(of: behaviorRecord.items)
        attachmentRecord.lengthSet = true
    }

    /// The tie for one step.
    @nonobjc final func influences(_ index: (any UIDynamicItem) -> Int) -> [DynamicsInfluence] {
        let record = attachmentRecord, list = behaviorRecord.items
        guard let first = list.first else { return [] }
        let a = index(first), b = list.count > 1 ? index(list[1]) : nil
        func offset(_ i: Int) -> UIOffset { i < record.offsets.count ? record.offsets[i] : .zero }
        switch record.style {
        case .items, .anchor, .limit:
            var tie = DynamicsAttachment(body: a)
            tie.offsetX = Double(offset(0).horizontal)
            tie.offsetY = Double(offset(0).vertical)
            if let b {
                tie.other = b
                tie.otherOffsetX = Double(offset(1).horizontal)
                tie.otherOffsetY = Double(offset(1).vertical)
            } else {
                tie.anchorX = Double(record.anchor.x)
                tie.anchorY = Double(record.anchor.y)
            }
            tie.length = Double(record.length)
            tie.frequency = record.style == .limit ? 0 : Double(record.frequency)
            tie.damping = Double(record.damping)
            tie.onlyPulls = record.style == .limit
            return [.attachment(tie)]
        case .fixed, .pin:
            guard let b, let second = list.dropFirst().first else { return [] }
            var tie = DynamicsAttachment(body: a)
            tie.other = b
            tie.offsetX = Double(record.anchor.x - first.center.x)
            tie.offsetY = Double(record.anchor.y - first.center.y)
            if record.pinOffsets == nil {
                record.pinOffsets = (tie.offsetX, tie.offsetY, Double(record.anchor.x - second.center.x), Double(record.anchor.y - second.center.y))
            }
            if let o = record.pinOffsets {
                tie.offsetX = o.0
                tie.offsetY = o.1
                tie.otherOffsetX = o.2
                tie.otherOffsetY = o.3
            }
            tie.keepsAngle = record.style == .fixed
            return [.attachment(tie)]
        case .sliding:
            var start = record.anchor
            if let second = list.dropFirst().first {
                start = CGPoint(x: first.center.x - second.center.x, y: first.center.y - second.center.y)
                if record.slideOrigin == nil { record.slideOrigin = start }
            } else if record.slideOrigin == nil {
                record.slideOrigin = record.anchor
            }
            let origin = record.slideOrigin ?? start
            var slide = DynamicsSlide(body: a, other: b, x: Double(origin.x), y: Double(origin.y), axisX: Double(record.axis.dx), axisY: Double(record.axis.dy))
            if b == nil {
                // The item's centre starts off the anchor; the line runs
                // through where it starts.
                if record.lineOrigin == nil { record.lineOrigin = first.center }
                slide.x = Double(record.lineOrigin!.x)
                slide.y = Double(record.lineOrigin!.y)
            }
            slide.minimum = Double(record.range.minimum)
            slide.maximum = Double(record.range.maximum)
            return [.slide(slide)]
        }
    }
}

/// An attachment's kind and values.
final class AttachmentRecord {
    enum Style: Int { case items, anchor, sliding, limit, fixed, pin }

    var style = Style.anchor
    var offsets: [UIOffset] = []
    var anchor = CGPoint.zero
    var axis = CGVector(dx: 1, dy: 0)
    var length: CGFloat = 0
    var lengthSet = false
    var damping: CGFloat = 0
    var frequency: CGFloat = 0
    var frictionTorque: CGFloat = 0
    var range = UIFloatRange(minimum: 0, maximum: 0)
    var pinOffsets: (Double, Double, Double, Double)?
    var slideOrigin: CGPoint?
    var lineOrigin: CGPoint?

    /// The distance between the tied points as the items are now.
    @MainActor func measuredLength(of items: [any UIDynamicItem]) -> CGFloat {
        guard let first = items.first else { return 0 }
        let o1 = offsets.first ?? .zero
        let p1 = CGPoint(x: first.center.x + o1.horizontal, y: first.center.y + o1.vertical)
        let p2: CGPoint
        if items.count > 1 {
            let o2 = offsets.count > 1 ? offsets[1] : .zero
            p2 = CGPoint(x: items[1].center.x + o2.horizontal, y: items[1].center.y + o2.vertical)
        } else {
            p2 = anchor
        }
        return hypot(p1.x - p2.x, p1.y - p2.y)
    }
}
