import Foundation
import CoreGraphics

@objc @implementation
extension UILayoutGuide {
    @nonobjc private var name = ""
    @nonobjc private var anchors: [Int: AnyObject] = [:]
    /// The rectangle the last layout gave the guide, in its owner's bounds coordinates.
    @nonobjc final var solvedFrame = CGRect.zero
    /// The guide's role for its owner: a guide that follows the safe area or the margins is placed by its owner.
    @nonobjc final var role = LayoutGuideRole.custom

    @objc override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}

    /// The guide's identifier, frame and view, as `ViewDescriptions.swift` writes them.
    @objc(_compatDescription) private func compatDescription() -> String { describedInFull }

    /// The guide's rectangle in its view. One the view places is where the view's margins and safe area have it now, also before
    /// the next layout.
    @objc var layoutFrame: CGRect {
        switch role {
        case .margins, .readable, .safeArea: owningView?.guideRect(role) ?? solvedFrame
        default: solvedFrame
        }
    }
    @objc weak var owningView: UIView?
    @objc var identifier: String {
        get { name }
        set { name = newValue }
    }

    @nonobjc private final func anchor<T: AnyObject>(_ attribute: Int) -> T {
        if let cached = anchors[attribute] as? T { return cached }
        let made = makeAnchor(self, attribute) as AnyObject
        anchors[attribute] = made
        return made as! T
    }

    @objc var leadingAnchor: NSLayoutXAxisAnchor { anchor(5) }
    @objc var trailingAnchor: NSLayoutXAxisAnchor { anchor(6) }
    @objc var leftAnchor: NSLayoutXAxisAnchor { anchor(1) }
    @objc var rightAnchor: NSLayoutXAxisAnchor { anchor(2) }
    @objc var topAnchor: NSLayoutYAxisAnchor { anchor(3) }
    @objc var bottomAnchor: NSLayoutYAxisAnchor { anchor(4) }
    @objc var widthAnchor: NSLayoutDimension { anchor(7) }
    @objc var heightAnchor: NSLayoutDimension { anchor(8) }
    @objc var centerXAnchor: NSLayoutXAxisAnchor { anchor(9) }
    @objc var centerYAnchor: NSLayoutYAxisAnchor { anchor(10) }
    @objc var hasAmbiguousLayout: Bool { false }

    @objc(constraintsAffectingLayoutForAxis:)
    func constraintsAffectingLayout(for axis: NSLayoutConstraint.Axis) -> [NSLayoutConstraint] {
        constraintsNaming(self, horizontal: axis == .horizontal, from: owningView)
    }

    @objc(_compatSetLayoutFrame:) func _compatSetLayoutFrame(_ frame: CGRect) { solvedFrame = frame }

    /// The layout frame converted from the owner's coordinates; a guide no view owns has no place.
    @objc(frameInView:) func frame(in referenceView: UIView) -> CGRect {
        guard let owner = owningView else { return .zero }
        return owner.convert(solvedFrame, to: referenceView)
    }
}

/// What a guide follows.
enum LayoutGuideRole: Equatable {
    /// Constraints place it.
    case custom
    /// It is its owner's bounds inside the safe area insets.
    case safeArea
    /// It is its owner's bounds inside the effective layout margins.
    case margins
    /// It is the part of the margins whose lines are short enough to read.
    case readable
    /// It is its owner's bounds: a scroll view's frame guide.
    case bounds
    /// Constraints place it, from the origin of its owner's content: a scroll view's content guide.
    case content
    /// It is a strip of a depth inside its owner's safe area, along one edge: a bar region's guide.
    case bar(edge: UIRectEdge, extent: CGFloat)
    /// It is the largest rectangle of a width to height ratio around the middle of its owner's bounds that stays in the safe
    /// area.
    case aspectFit(ratio: CGFloat)

    /// Whether constraints, rather than the owner, decide the guide's frame.
    var isPlacedByConstraints: Bool { self == .custom || self == .content }
}

/// The active constraints, from a view up through its superviews, that name an item along one axis.
@MainActor
func constraintsNaming(_ item: AnyObject, horizontal: Bool, from start: UIView?) -> [NSLayoutConstraint] {
    var found: [NSLayoutConstraint] = []
    var holder = start
    while let view = holder {
        for constraint in view.constraints {
            let sides = referencedItems(constraint.firstSideItem, constraint.firstNumberValue)
                + referencedItems(constraint.secondSideItem, constraint.secondNumberValue)
            guard sides.contains(where: { $0 === item }) else { continue }
            let number = constraint.firstNumberValue == anchorDifferenceAttribute ? constraint.secondNumberValue : constraint.firstNumberValue
            if [1, 2, 5, 6, 7, 9, 13, 14, 17, 18, 19].contains(number) == horizontal { found.append(constraint) }
        }
        holder = view.superview
    }
    return found
}
