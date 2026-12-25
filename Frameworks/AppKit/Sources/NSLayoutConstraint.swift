#if os(macOS)
import AppKitPrivate
import Foundation

// Constraints and anchors are CoreAutoLayout's classes, the framework under
// AppKit and UIKit. This is what AppKit's layout reads of them, and what
// CoreAutoLayout asks of AppKit's views. An attribute number is the
// NSLayoutAttribute raw value: left 1, right 2, top 3, bottom 4, leading 5,
// trailing 6, width 7, height 8, center x 9, center y 10, last baseline 11,
// first baseline 12. A "difference" anchor, the distance between two x or two
// y anchors, keeps the two it was made from as its item.

/// The attribute number of the difference of two dimensions.
let dimensionDifferenceAttribute = Int.min

/// The view an item stands for: a view itself, or the owner of a guide.
func layoutView(of item: AnyObject?) -> NSView? {
    if let view = item as? NSView { return view }
    return (item as? NSLayoutGuide)?.owningView
}

/// An object that is known to be an anchor, as one. A conditional cast would find the class by its name,
/// which is the system's in a process that has the system's CoreAutoLayout loaded as well.
func layoutAnchor(_ object: AnyObject) -> NSLayoutAnchor<AnyObject> { unsafeBitCast(object, to: NSLayoutAnchor<AnyObject>.self) }

/// The items a constraint side mentions, looking into difference anchors.
func referencedItems(_ item: Any?, _ attribute: Int) -> [AnyObject] {
    guard let item else { return [] }
    if attribute == dimensionDifferenceAttribute, let pair = item as? [AnyObject], pair.count == 2 {
        return pair.map(layoutAnchor).flatMap { referencedItems($0._compatItem, $0._compatAttribute) }
    }
    return [item as AnyObject]
}

extension NSLayoutConstraint {
    /// The attribute numbers the solver reads, with differences kept.
    final var firstNumberValue: Int { _compatFirstAttribute }
    final var secondNumberValue: Int { _compatSecondAttribute }
    final var priorityNumber: Float { priority.rawValue }
    /// The items the solver reads: the pair of anchors of a difference, where the public property is nil.
    final var firstSideItem: Any? { _compatFirstItem }
    final var secondSideItem: Any? { _compatSecondItem }
}

extension NSView {
    /// The constraints a format in the visual language stands for, which CoreAutoLayout asks of the views'
    /// framework: the standard spaces are AppKit's.
    @objc(_compatConstraintsWithVisualFormat:options:metrics:views:)
    class func _compatConstraints(withVisualFormat format: String, options opts: UInt, metrics: [String: Any]?,
                                  views: [String: Any]) -> [NSLayoutConstraint] {
        var numbers: [String: Double] = [:]
        for (key, value) in metrics ?? [:] { if let number = value as? NSNumber { numbers[key] = number.doubleValue } }
        let alignment = opts & 0xFFFF
        // QUIRK: a format that cannot be read raises NSInvalidArgumentException,
        // its reason starting "Unable to parse constraint format: ": a syntax
        // error, an unknown view or metric, an edge of a superview the views
        // lack, or an empty string. Observed on macOS 27.0.1; pinned by
        // LayoutGapTests.
        func refuse(_ why: String) -> [NSLayoutConstraint] {
            NSException(name: .invalidArgumentException, reason: "Unable to parse constraint format: \(why)").raise()
            return []
        }
        if format.allSatisfy(\.isWhitespace) { return refuse("It's an empty string.") }
        let specs: [VisualFormatConstraint]
        do {
            specs = try VisualFormat.constraints(format, alignment: alignment, metrics: numbers, known: { views[$0] != nil })
        } catch let error as VisualFormatError {
            return refuse(error.message)
        } catch {
            return refuse("\(error)")
        }
        let superview = views.values.lazy.compactMap { ($0 as? NSView)?.superview }.first
        let usesSuperview = specs.contains { spec in
            if case .superview = spec.first { return true }
            if case .superview? = spec.second { return true }
            return false
        }
        if usesSuperview, superview == nil { return refuse("Unable to interpret '|' character, because the related view doesn't have a superview\n\(format)") }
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
            constraint.priority = NSLayoutConstraint.Priority(spec.priority)
            return constraint
        }
    }

    /// Lays the views out again after the constant or the priority of a constraint this view holds changed.
    @objc(_compatConstraintChanged:) func _compatConstraintChanged(_ constraint: NSLayoutConstraint) {
        markLayoutNeeded()
    }
}

// A guide is a rectangle that constraints use in place of a view; here it
// stands for its owning view.
@objc @implementation
extension NSLayoutGuide {
    private var guideIdentifier = NSUserInterfaceItemIdentifier("")

    @objc override init() { super.init() }
    /// Reads the guide's identifier; its view adds it.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let name = coder.decodeObject(forKey: "NSLayoutGuideIdentifier") as? String { guideIdentifier = NSUserInterfaceItemIdentifier(name) }
    }
    /// Writes the guide's identifier.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(guideIdentifier.rawValue, forKey: "NSLayoutGuideIdentifier")
        coder.encode(false, forKey: "NSLayoutGuideLockedToOwningView")
        coder.encode(false, forKey: "NSLayoutGuideNegativeSize")
        coder.encode(true, forKey: "NSShouldBeArchived")
    }

    /// The rectangle the last layout gave the guide, in its owner's coordinates.
    @nonobjc final var solvedFrame = NSRect.zero
    @objc var frame: NSRect { solvedFrame }
    @objc weak var owningView: NSView?
    @objc var identifier: NSUserInterfaceItemIdentifier {
        get { guideIdentifier }
        set { guideIdentifier = newValue }
    }
    @objc var leadingAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor._compatAnchor(withItem: self, attribute: 5) }
    @objc var trailingAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor._compatAnchor(withItem: self, attribute: 6) }
    @objc var leftAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor._compatAnchor(withItem: self, attribute: 1) }
    @objc var rightAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor._compatAnchor(withItem: self, attribute: 2) }
    @objc var topAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor._compatAnchor(withItem: self, attribute: 3) }
    @objc var bottomAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor._compatAnchor(withItem: self, attribute: 4) }
    @objc var widthAnchor: NSLayoutDimension { NSLayoutDimension._compatAnchor(withItem: self, attribute: 7) }
    @objc var heightAnchor: NSLayoutDimension { NSLayoutDimension._compatAnchor(withItem: self, attribute: 8) }
    @objc var centerXAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor._compatAnchor(withItem: self, attribute: 9) }
    @objc var centerYAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor._compatAnchor(withItem: self, attribute: 10) }
    @objc var hasAmbiguousLayout: Bool { false }
    @objc(constraintsAffectingLayoutForOrientation:)
    func constraintsAffectingLayout(for orientation: NSLayoutConstraint.Orientation) -> [NSLayoutConstraint] {
        owningView?.constraintsAffectingLayout(for: orientation) ?? []
    }
}
#endif
