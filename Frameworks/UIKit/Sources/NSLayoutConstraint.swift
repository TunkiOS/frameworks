import UIKitPrivate
import Foundation
import CoreGraphics

// Constraints and anchors are CoreAutoLayout's classes, the framework under UIKit and AppKit. This is what
// UIKit's layout reads of them, and what CoreAutoLayout asks of UIKit's views. An attribute number is the
// NSLayoutAttribute raw value: left 1, right 2, top 3, bottom 4, leading 5, trailing 6, width 7, height 8,
// center x 9, center y 10, last baseline 11, first baseline 12, then the margin attributes 13 to 20. The
// distance between two anchors keeps the pair as its item, under the attribute number `Int.min`.

/// The attribute number of the distance between two anchors.
let anchorDifferenceAttribute = Int.min

/// The view an item stands for: a view itself, or the owner of a guide.
func layoutView(of item: AnyObject?) -> UIView? {
    if let view = item as? UIView { return view }
    return (item as? UILayoutGuide)?.owningView
}

/// An object that is known to be an anchor, as one. A conditional cast would find the class by its name,
/// which is the system's in a process that has the system's CoreAutoLayout loaded as well.
func layoutAnchor(_ object: AnyObject) -> NSLayoutAnchor<AnyObject> { unsafeBitCast(object, to: NSLayoutAnchor<AnyObject>.self) }

/// The items one side of a constraint names, looking into the anchors of a distance.
func referencedItems(_ item: AnyObject?, _ attribute: Int) -> [AnyObject] {
    guard let item else { return [] }
    if attribute == anchorDifferenceAttribute, let pair = item as? [AnyObject], pair.count == 2 {
        return pair.map(layoutAnchor).flatMap { referencedItems($0._compatItem as AnyObject?, $0._compatAttribute) }
    }
    return [item]
}

extension NSLayoutConstraint {
    /// The attribute numbers the solver reads, with distances kept.
    @nonobjc var firstNumberValue: Int { _compatFirstAttribute }
    @nonobjc var secondNumberValue: Int { _compatSecondAttribute }
    @nonobjc var priorityNumber: Float { priority.rawValue }
    /// The items the solver reads: the pair of anchors of a distance, where the public property is nil.
    @nonobjc var firstSideItem: AnyObject? { _compatFirstItem as AnyObject? }
    @nonobjc var secondSideItem: AnyObject? { _compatSecondItem as AnyObject? }

    /// The view the constraint is installed on.
    @nonobjc var installedOn: UIView? { _compatInstalledView as? UIView }

    /// Marks the constraint as installed on a view, or on none; it is active while it is installed.
    @nonobjc func setInstalled(on view: UIView?) { _compatInstalledView = view }
}

extension UIView {
    /// The constraints a format in the visual language stands for, which CoreAutoLayout asks of the views'
    /// framework: the standard spaces and the margins they tie views to are UIKit's.
    @objc(_compatConstraintsWithVisualFormat:options:metrics:views:)
    class func _compatConstraints(withVisualFormat format: String, options opts: UInt, metrics: [String: Any]?,
                                  views: [String: Any]) -> [NSLayoutConstraint] {
        var numbers: [String: Double] = [:]
        for (key, value) in metrics ?? [:] { if let number = value as? NSNumber { numbers[key] = number.doubleValue } }
        func refuse(_ why: String) -> [NSLayoutConstraint] {
            NSException(name: .invalidArgumentException, reason: "Unable to parse constraint format: \(why)").raise()
            return []
        }
        if format.allSatisfy(\.isWhitespace) { return refuse("It's an empty string.") }
        let specs: [VisualFormatConstraint]
        do {
            specs = try VisualFormat.constraints(format, options: opts, metrics: numbers, known: { views[$0] != nil })
        } catch let error as VisualFormatError {
            return refuse(error.message)
        } catch {
            return refuse("\(error)")
        }
        let superview = views.values.lazy.compactMap { ($0 as? UIView)?.superview }.first
        let usesSuperview = specs.contains { spec in
            if case .superview = spec.first { return true }
            if case .superview? = spec.second { return true }
            return false
        }
        if usesSuperview, superview == nil {
            return refuse("Unable to interpret '|' character, because the related view doesn't have a superview\n\(format)")
        }
        func item(_ spec: VisualFormatItem?) -> Any? {
            switch spec {
            case .superview: return superview
            case .view(let name): return views[name]
            case nil: return nil
            }
        }
        return specs.compactMap { spec in
            guard let first = item(spec.first) else { return nil }
            let second = item(spec.second)
            if spec.second != nil, second == nil { return nil }
            let constraint = NSLayoutConstraint(firstItem: first, attribute: spec.firstAttribute, relation: spec.relation, secondItem: second,
                                  attribute: spec.secondAttribute, multiplier: 1, constant: CGFloat(spec.constant))
            constraint.priority = UILayoutPriority(spec.priority)
            return constraint
        }
    }

    /// The system's space from one side of a constraint to the other, a number of times over, which CoreAutoLayout
    /// asks for a constraint made with the system's spacing.
    /// QUIRK: between two edges it is 8 points a time, taken up to a whole pixel, and never less than nothing; a baseline
    /// among the two makes it follow the fonts of both items (`BaselineSpacing`). Observed on Mac Catalyst 27.0, pinned by
    /// runBaselineSpacingTests.
    @objc(_compatSpacingFromItem:attribute:toItem:attribute:multiplier:)
    class func _compatSpacing(from item: AnyObject?, attribute: Int, to other: AnyObject?, attribute otherAttribute: Int, multiplier: CGFloat) -> CGFloat {
        let scale = layoutView(of: other)?.traitCollection.displayScale ?? 1
        let baselines = [11, 12], distance: Double
        if baselines.contains(attribute) || baselines.contains(otherAttribute) {
            distance = baselineDistance(from: item as? UIView, to: other as? UIView)
        } else {
            distance = BaselineSpacing.edges
        }
        return CGFloat(BaselineSpacing.constant(distance, multiplier: Double(multiplier), scale: Double(scale)))
    }

    /// Lays the views out again after the constant or the priority of a constraint this view holds changed.
    @objc(_compatConstraintChanged:) func _compatConstraintChanged(_ constraint: NSLayoutConstraint) {
        constraintsChanged(near: self)
    }
}

/// An anchor of the class that suits an attribute.
func makeAnchor(_ item: AnyObject, _ attribute: Int) -> NSLayoutAnchor<AnyObject> {
    let made: NSObject
    switch attribute {
    case 7, 8, anchorDifferenceAttribute: made = NSLayoutDimension._compatAnchor(withItem: item, attribute: attribute)
    case 3, 4, 10, 11, 12, 15, 16, 20: made = NSLayoutYAxisAnchor._compatAnchor(withItem: item, attribute: attribute)
    default: made = NSLayoutXAxisAnchor._compatAnchor(withItem: item, attribute: attribute)
    }
    return unsafeDowncast(made, to: NSLayoutAnchor<AnyObject>.self)
}
