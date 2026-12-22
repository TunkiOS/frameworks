import UIKitPrivate
import Foundation
import CoreGraphics

// Constraints. An attribute number is the NSLayoutAttribute raw value: left 1,
// right 2, top 3, bottom 4, leading 5, trailing 6, width 7, height 8, center
// x 9, center y 10, last baseline 11, first baseline 12, then the margin
// attributes 13 to 20. The distance between two anchors keeps the pair as its
// item, under the attribute number `Int.min`.

/// The attribute number of the distance between two anchors.
let anchorDifferenceAttribute = Int.min

/// The view an item stands for: a view itself, or the owner of a guide.
func layoutView(of item: AnyObject?) -> UIView? {
    if let view = item as? UIView { return view }
    return (item as? UILayoutGuide)?.owningView
}

/// The items one side of a constraint names, looking into the anchors of a distance.
func referencedItems(_ item: AnyObject?, _ attribute: Int) -> [AnyObject] {
    guard let item else { return [] }
    if attribute == anchorDifferenceAttribute, let pair = item as? [NSLayoutAnchor<AnyObject>], pair.count == 2 {
        return pair.flatMap { referencedItems($0._compatItem as AnyObject?, $0._compatAttribute) }
    }
    return [item]
}

@objc @implementation
extension NSLayoutConstraint {
    /// The pair of anchors of a distance, held as it is made for the constraint; the items are not retained.
    @nonobjc private let firstPair: AnyObject?
    @nonobjc private let secondPair: AnyObject?
    @nonobjc private let firstNumber: Int
    @nonobjc private let secondNumber: Int
    @nonobjc private let relationNumber: Int
    @nonobjc private let multiplierValue: CGFloat
    @nonobjc private var constantValue: CGFloat
    @nonobjc private var priorityValue: Float = 1000
    @nonobjc private var activeFlag = false
    @nonobjc private var archivedFlag = false
    @nonobjc private var identifierValue: String?
    /// The view the constraint is installed on.
    @nonobjc weak var installedOn: UIView?

    @objc(initWithFirstItem:attribute:relation:secondItem:attribute:multiplier:constant:)
    init(firstItem item1: Any?, attribute attr1: Int, relation: Int, secondItem item2: Any?, attribute attr2: Int,
         multiplier: CGFloat, constant c: CGFloat) {
        let first = item1 as AnyObject?, second = item2 as AnyObject?
        firstPair = attr1 == anchorDifferenceAttribute ? first : nil
        secondPair = attr2 == anchorDifferenceAttribute ? second : nil
        firstItem = first
        secondItem = second
        firstNumber = attr1
        secondNumber = item2 == nil ? 0 : attr2
        relationNumber = relation
        multiplierValue = multiplier
        constantValue = c
        super.init()
    }

    @objc(constraintsWithVisualFormat:options:metrics:views:)
    class func constraints(withVisualFormat format: String, options opts: NSLayoutConstraint.FormatOptions, metrics: [String: Any]?,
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
            specs = try VisualFormat.constraints(format, options: opts.rawValue, metrics: numbers, known: { views[$0] != nil })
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
            constraint.priorityValue = spec.priority
            return constraint
        }
    }

    /// How firmly the constraint is held. Changing it lays the views out again.
    @objc var priority: UILayoutPriority {
        get { UILayoutPriority(priorityValue) }
        set {
            priorityValue = newValue.rawValue
            constraintsChanged(near: installedOn)
        }
    }
    /// Whether the constraint is written when its views are archived; kept only.
    @objc var shouldBeArchived: Bool {
        get { archivedFlag }
        set { archivedFlag = newValue }
    }
    /// The first item: a view, a guide, or the pair of anchors of a distance; not retained.
    @objc unowned(unsafe) var firstItem: AnyObject?
    /// The second item, nil for a constant; not retained.
    @objc unowned(unsafe) var secondItem: AnyObject?
    /// The first attribute; none for a distance.
    @objc var firstAttribute: NSLayoutConstraint.Attribute { NSLayoutConstraint.Attribute(rawValue: publicNumber(firstNumber)) ?? .notAnAttribute }
    /// The second attribute; none for a constant or a distance.
    @objc var secondAttribute: NSLayoutConstraint.Attribute { NSLayoutConstraint.Attribute(rawValue: publicNumber(secondNumber)) ?? .notAnAttribute }
    /// An anchor for the first item and attribute.
    @objc var firstAnchor: NSLayoutAnchor<AnyObject> { makeAnchor(firstItem ?? NSNull(), firstNumber) }
    /// An anchor for the second item and attribute, nil for a constant.
    @objc var secondAnchor: NSLayoutAnchor<AnyObject>? { secondItem.map { makeAnchor($0, secondNumber) } }
    /// Equal, at most or at least.
    @objc var relation: NSLayoutConstraint.Relation { NSLayoutConstraint.Relation(rawValue: relationNumber) ?? .equal }
    /// The factor on the second attribute.
    @objc var multiplier: CGFloat { multiplierValue }
    /// The amount added. Changing it lays the views out again.
    @objc var constant: CGFloat {
        get { constantValue }
        set {
            constantValue = newValue
            constraintsChanged(near: installedOn)
        }
    }
    /// Whether the constraint is in force: installed on the nearest view that holds all its items.
    @objc(active) var isActive: Bool {
        @objc(isActive) get { activeFlag }
        @objc(setActive:) set {
            guard newValue != activeFlag else { return }
            if newValue {
                guard let holder = holderView else {
                    NSException(name: .genericException, reason: "Unable to activate constraint with anchors \(firstAnchor) and \(String(describing: secondAnchor)) because they have no common ancestor.").raise()
                    return
                }
                holder.addConstraint(self)
            } else {
                installedOn?.removeConstraint(self)
            }
        }
    }
    /// A name for debugging.
    @objc var identifier: String? {
        get { identifierValue }
        set { identifierValue = newValue }
    }

    @objc(activateConstraints:) class func activate(_ constraints: [NSLayoutConstraint]) { for item in constraints { item.isActive = true } }
    @objc(deactivateConstraints:) class func deactivate(_ constraints: [NSLayoutConstraint]) { for item in constraints { item.isActive = false } }

    @objc public override var description: String {
        let relation = ["<=", "==", ">="][relationNumber + 1]
        func side(_ item: AnyObject?, _ number: Int) -> String {
            guard let item else { return "" }
            return "\(type(of: item)):\(number == anchorDifferenceAttribute ? "distance" : String(number))"
        }
        var text = "<NSLayoutConstraint \(side(firstItem, firstNumber)) \(relation) "
        if secondItem != nil { text += "\(side(secondItem, secondNumber)) * \(multiplierValue) + " }
        return text + "\(constantValue) @\(priorityValue)>"
    }
}

extension NSLayoutConstraint {
    /// The attribute numbers the solver reads, with distances kept.
    @nonobjc var firstNumberValue: Int { firstNumber }
    @nonobjc var secondNumberValue: Int { secondNumber }
    @nonobjc var priorityNumber: Float { priorityValue }

    /// Marks the constraint as installed on a view, or on none.
    @nonobjc func setInstalled(on view: UIView?) {
        installedOn = view
        activeFlag = view != nil
    }

    /// The attribute number the public property reports; a distance has none.
    @nonobjc private func publicNumber(_ number: Int) -> Int { number == anchorDifferenceAttribute ? 0 : number }

    /// The nearest view that holds every item: the closest common ancestor of the items' views.
    @nonobjc var holderView: UIView? {
        let views = (referencedItems(firstItem, firstNumber) + referencedItems(secondItem, secondNumber)).compactMap { layoutView(of: $0) }
        guard var ancestor = views.first else { return nil }
        for view in views.dropFirst() {
            guard let shared = closestCommonAncestor(ancestor, view) else { return nil }
            ancestor = shared
        }
        return ancestor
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

/// The closest view that is, or is above, both views.
@MainActor
func closestCommonAncestor(_ a: UIView, _ b: UIView) -> UIView? {
    var chain: [ObjectIdentifier] = []
    var current: UIView? = a
    while let view = current { chain.append(ObjectIdentifier(view)); current = view.superview }
    current = b
    while let view = current {
        if chain.contains(ObjectIdentifier(view)) { return view }
        current = view.superview
    }
    return nil
}
