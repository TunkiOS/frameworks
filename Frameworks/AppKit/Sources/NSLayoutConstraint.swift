#if os(macOS)
import AppKitPrivate
import Foundation

// Constraints and the anchors that make them. An attribute number is the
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

/// The items a constraint side mentions, looking into difference anchors.
func referencedItems(_ item: Any?, _ attribute: Int) -> [AnyObject] {
    guard let item else { return [] }
    if attribute == dimensionDifferenceAttribute, let pair = item as? [AnyObject], pair.count == 2,
       let first = pair[0] as? NSLayoutAnchor<AnyObject>, let second = pair[1] as? NSLayoutAnchor<AnyObject> {
        return referencedItems(first.item, first.attributeNumber) + referencedItems(second.item, second.attributeNumber)
    }
    return [item as AnyObject]
}

/// One side of a constraint: an item held weakly, or the pair of anchors a difference is made of, held strongly.
struct ConstraintSide {
    weak var object: AnyObject?
    var pair: [AnyObject]?
    init(_ item: Any?) {
        if let pair = item as? [AnyObject], pair.count == 2, !(item is NSView) { self.pair = pair } else { object = item as AnyObject? }
    }
    var value: Any? { pair ?? object }
}

private func makeAnchor(_ item: Any, _ attribute: Int) -> NSLayoutAnchor<AnyObject> {
    switch attribute {
    case 7, 8, dimensionDifferenceAttribute:
        return unsafeBitCast(NSLayoutDimension(item: item, attribute: attribute), to: NSLayoutAnchor<AnyObject>.self)
    case 3, 4, 10, 11, 12:
        return unsafeBitCast(NSLayoutYAxisAnchor(item: item, attribute: attribute), to: NSLayoutAnchor<AnyObject>.self)
    default:
        return unsafeBitCast(NSLayoutXAxisAnchor(item: item, attribute: attribute), to: NSLayoutAnchor<AnyObject>.self)
    }
}

@objc @implementation
extension NSLayoutConstraint {
    @nonobjc private var firstSide: ConstraintSide
    @nonobjc private var secondSide: ConstraintSide
    private let firstNumber: Int
    private let secondNumber: Int
    private let relationNumber: Int
    private let multiplierValue: CGFloat
    private var constantValue: CGFloat
    private var priorityValue: Float = 1000
    private var activeFlag = false
    private var archivedFlag = false
    private var identifierValue: String?
    private var animationsValue: [NSAnimatablePropertyKey: Any] = [:]

    @objc(initWithFirstItem:attribute:relation:secondItem:attribute:multiplier:constant:)
    init(firstItem item1: Any?, attribute attr1: Int, relation: Int, secondItem item2: Any?, attribute attr2: Int, multiplier: CGFloat, constant c: CGFloat) {
        firstSide = ConstraintSide(item1)
        secondSide = ConstraintSide(item2)
        firstItem = item1 as AnyObject?
        secondItem = item2 as AnyObject?
        firstNumber = attr1
        secondNumber = attr2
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
        let alignment = opts.rawValue & 0xFFFF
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
            constraint.priorityValue = spec.priority
            return constraint
        }
    }

    @objc var priority: NSLayoutConstraint.Priority {
        get { NSLayoutConstraint.Priority(priorityValue) }
        set { priorityValue = newValue.rawValue; relayout() }
    }
    @objc var shouldBeArchived: Bool {
        get { archivedFlag }
        set { archivedFlag = newValue }
    }
    @objc unowned(unsafe) var firstItem: AnyObject?
    @objc unowned(unsafe) var secondItem: AnyObject?
    @objc var firstAttribute: NSLayoutConstraint.Attribute { NSLayoutConstraint.Attribute(rawValue: symbolicNumber(firstNumber)) ?? .notAnAttribute }
    @objc var secondAttribute: NSLayoutConstraint.Attribute { NSLayoutConstraint.Attribute(rawValue: symbolicNumber(secondNumber)) ?? .notAnAttribute }
    @nonobjc private var firstAnchorCache: NSLayoutAnchor<AnyObject>?
    @nonobjc private var secondAnchorCache: NSLayoutAnchor<AnyObject>?
    @objc var firstAnchor: NSLayoutAnchor<AnyObject> {
        if let cached = firstAnchorCache { return cached }
        let made = makeAnchor(firstSide.value ?? NSObject(), firstNumber)
        firstAnchorCache = made
        return made
    }
    @objc var secondAnchor: NSLayoutAnchor<AnyObject>? {
        if let cached = secondAnchorCache { return cached }
        let made = secondSide.value.map { makeAnchor($0, secondNumber) }
        secondAnchorCache = made
        return made
    }
    @objc var relation: NSLayoutConstraint.Relation { NSLayoutConstraint.Relation(rawValue: relationNumber) ?? .equal }
    @objc var multiplier: CGFloat { multiplierValue }
    @objc var constant: CGFloat {
        get { constantValue }
        set { constantValue = newValue; relayout() }
    }
    @objc(active) var isActive: Bool {
        @objc(isActive) get { activeFlag }
        @objc(setActive:) set {
            guard newValue != activeFlag else { return }
            activeFlag = newValue
            guard let holder = holderView else { return }
            if newValue { holder.addConstraint(self) } else { holder.removeConstraint(self) }
        }
    }
    @objc var identifier: String? {
        get { identifierValue }
        set { identifierValue = newValue }
    }

    @objc(activateConstraints:) class func activate(_ constraints: [NSLayoutConstraint]) { for item in constraints { item.isActive = true } }
    @objc(deactivateConstraints:) class func deactivate(_ constraints: [NSLayoutConstraint]) { for item in constraints { item.isActive = false } }

    // The animation container methods: changes are made at once.
    @objc func animator() -> Self { self }
    @objc var animations: [NSAnimatablePropertyKey: Any] {
        get { animationsValue }
        set { animationsValue = newValue }
    }
    @objc(animationForKey:) func animation(forKey key: NSAnimatablePropertyKey) -> Any? { animationsValue[key] }
    @objc(defaultAnimationForKey:) class func defaultAnimation(forKey key: NSAnimatablePropertyKey) -> Any? { nil }

    /// The attribute number the public property reports; a difference anchor has none.
    private final func symbolicNumber(_ number: Int) -> Int { number == dimensionDifferenceAttribute ? 0 : number }
    final var firstNumberValue: Int { firstNumber }
    final var secondNumberValue: Int { secondNumber }
    final var priorityNumber: Float { priorityValue }

    /// The nearest view that holds all the items: the closest common ancestor of their views.
    final var holderView: NSView? {
        let views = (referencedItems(firstSide.value, firstNumber) + referencedItems(secondSide.value, secondNumber)).compactMap { layoutView(of: $0) }
        guard var ancestor = views.first else { return nil }
        for view in views.dropFirst() {
            guard let shared = ancestor.ancestorShared(with: view) else { return nil }
            ancestor = shared
        }
        return ancestor
    }

    private final func relayout() { holderView?.markLayoutNeeded() }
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
    @objc var leadingAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor(item: self, attribute: 5) }
    @objc var trailingAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor(item: self, attribute: 6) }
    @objc var leftAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor(item: self, attribute: 1) }
    @objc var rightAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor(item: self, attribute: 2) }
    @objc var topAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor(item: self, attribute: 3) }
    @objc var bottomAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor(item: self, attribute: 4) }
    @objc var widthAnchor: NSLayoutDimension { NSLayoutDimension(item: self, attribute: 7) }
    @objc var heightAnchor: NSLayoutDimension { NSLayoutDimension(item: self, attribute: 8) }
    @objc var centerXAnchor: NSLayoutXAxisAnchor { NSLayoutXAxisAnchor(item: self, attribute: 9) }
    @objc var centerYAnchor: NSLayoutYAxisAnchor { NSLayoutYAxisAnchor(item: self, attribute: 10) }
    @objc var hasAmbiguousLayout: Bool { false }
    @objc(constraintsAffectingLayoutForOrientation:)
    func constraintsAffectingLayout(for orientation: NSLayoutConstraint.Orientation) -> [NSLayoutConstraint] {
        owningView?.constraintsAffectingLayout(for: orientation) ?? []
    }
}
#endif
