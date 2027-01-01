import UIKitPrivate
import Foundation
import CoreGraphics

// A stack view keeps no constraint objects of its own: its arrangement is
// worked out as constraints each time the tree is laid out
// (UIKitPrivate's StackArrangement), and solved with the rest.

@objc @implementation
extension UIStackView {
    @nonobjc private var arranged: [UIView] = []
    @nonobjc private var customSpacing: [ObjectIdentifier: CGFloat] = [:]
    @nonobjc private var axisValue = NSLayoutConstraint.Axis.horizontal
    @nonobjc private var distributionValue = UIStackView.Distribution.fill
    @nonobjc private var alignmentValue = UIStackView.Alignment.fill
    @nonobjc private var spacingValue: CGFloat = 0
    @nonobjc private var baselineRelative = false
    @nonobjc private var marginsRelative = false

    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        // QUIRK: a stack view's margins are zero until they are set; observed on Mac Catalyst 27.0, pinned by
        // runControlDefaultTests.
        layoutRecord.margins = .zero
    }

    @objc(initWithCoder:) public required init(coder: NSCoder) {
        super.init(coder: coder)!
        if !coder.containsValue(forKey: ViewArchiveKey.margins) { layoutRecord.margins = .zero }
        axisValue = NSLayoutConstraint.Axis(rawValue: coder.decodeInteger(forKey: "UIStackViewAxis")) ?? .horizontal
        distributionValue = UIStackView.Distribution(rawValue: coder.decodeInteger(forKey: "UIStackViewDistribution")) ?? .fill
        alignmentValue = UIStackView.Alignment(rawValue: coder.decodeInteger(forKey: "UIStackViewAlignment")) ?? .fill
        spacingValue = CGFloat(coder.decodeDouble(forKey: "UIStackViewSpacing"))
        baselineRelative = coder.decodeBool(forKey: "UIStackViewBaselineRelative")
        marginsRelative = coder.decodeBool(forKey: "UIStackViewLayoutMarginsRelative")
        for view in coder.decoded("UIStackViewArrangedSubviews", as: NSArray.self) as? [UIView] ?? [] { addArrangedSubview(view) }
    }

    /// Writes the arrangement after the view's own values.
    /// QUIRK: the spaces that views have of their own are left out; observed on Mac Catalyst 27.0, pinned by
    /// runStackArchiveTests.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(axisValue.rawValue, forKey: "UIStackViewAxis")
        coder.encode(distributionValue.rawValue, forKey: "UIStackViewDistribution")
        coder.encode(alignmentValue.rawValue, forKey: "UIStackViewAlignment")
        coder.encode(Double(spacingValue), forKey: "UIStackViewSpacing")
        coder.encode(baselineRelative, forKey: "UIStackViewBaselineRelative")
        coder.encode(marginsRelative, forKey: "UIStackViewLayoutMarginsRelative")
        if !arranged.isEmpty { coder.encode(arranged as NSArray, forKey: "UIStackViewArrangedSubviews") }
    }

    @objc(initWithArrangedSubviews:) convenience init(arrangedSubviews views: [UIView]) {
        self.init(frame: .zero)
        for view in views { addArrangedSubview(view) }
    }

    @objc var arrangedSubviews: [UIView] { arranged }

    @objc(addArrangedSubview:) func addArrangedSubview(_ view: UIView) { insertArrangedSubview(view, at: UInt(arranged.count)) }

    @objc(removeArrangedSubview:) func removeArrangedSubview(_ view: UIView) {
        guard let index = arranged.firstIndex(where: { $0 === view }) else { return }
        arranged.remove(at: index)
        customSpacing[ObjectIdentifier(view)] = nil
        constraintsChanged(near: self)
    }

    @objc(insertArrangedSubview:atIndex:) func insertArrangedSubview(_ view: UIView, at index: UInt) {
        let stackIndex = Int(index)
        guard view !== self else { return }
        if let current = arranged.firstIndex(where: { $0 === view }) {
            arranged.remove(at: current)
        }
        arranged.insert(view, at: min(max(stackIndex, 0), arranged.count))
        view.translatesAutoresizingMaskIntoConstraints = false
        if view.superview !== self { addSubview(view) }
        ConstraintEngine.inUse = true
        constraintsChanged(near: self)
    }

    @objc var axis: NSLayoutConstraint.Axis {
        get { axisValue }
        set { axisValue = newValue; constraintsChanged(near: self) }
    }

    @objc var distribution: UIStackView.Distribution {
        get { distributionValue }
        set { distributionValue = newValue; constraintsChanged(near: self) }
    }

    @objc var alignment: UIStackView.Alignment {
        get { alignmentValue }
        set { alignmentValue = newValue; constraintsChanged(near: self) }
    }

    @objc var spacing: CGFloat {
        get { spacingValue }
        set { spacingValue = newValue; constraintsChanged(near: self) }
    }

    @objc(setCustomSpacing:afterView:) func setCustomSpacing(_ spacing: CGFloat, after arrangedSubview: UIView) {
        guard arranged.contains(where: { $0 === arrangedSubview }) else { return }
        customSpacing[ObjectIdentifier(arrangedSubview)] = spacing == UIStackView.spacingUseDefault ? nil : spacing
        constraintsChanged(near: self)
    }

    @objc(customSpacingAfterView:) func customSpacing(after arrangedSubview: UIView) -> CGFloat {
        customSpacing[ObjectIdentifier(arrangedSubview)] ?? UIStackView.spacingUseDefault
    }

    @objc(baselineRelativeArrangement) var isBaselineRelativeArrangement: Bool {
        @objc(isBaselineRelativeArrangement) get { baselineRelative }
        @objc(setBaselineRelativeArrangement:) set { baselineRelative = newValue; constraintsChanged(near: self) }
    }

    @objc(layoutMarginsRelativeArrangement) var isLayoutMarginsRelativeArrangement: Bool {
        @objc(isLayoutMarginsRelativeArrangement) get { marginsRelative }
        @objc(setLayoutMarginsRelativeArrangement:) set { marginsRelative = newValue; constraintsChanged(near: self) }
    }

    /// The view whose baseline is the stack's: one of the arranged views, or the stack while it has none to show.
    @objc(viewForFirstBaselineLayout) public override var forFirstBaselineLayout: UIView { baselineView(first: true) { $0.frame.height } }
    @objc(viewForLastBaselineLayout) public override var forLastBaselineLayout: UIView { baselineView(first: false) { $0.frame.height } }

    /// A subview taken out of the stack leaves the arrangement too.
    @objc public override func willRemoveSubview(_ subview: UIView) {
        super.willRemoveSubview(subview)
        if let index = arranged.firstIndex(where: { $0 === subview }) {
            arranged.remove(at: index)
            customSpacing[ObjectIdentifier(subview)] = nil
        }
    }
}

extension UIStackView {
    /// The stack's arrangement for the layout model, with the model's indices of the stack and its arranged views.
    @nonobjc func arrangement(stackIndex: Int, arranged indices: [Int]) -> StackDescription {
        var description = StackDescription(stack: stackIndex, arranged: indices)
        let horizontal = axis == .horizontal
        description.vertical = !horizontal
        description.distribution = distribution.rawValue
        // The model numbers alignments fill 0, leading 1, first baseline 2, center 3, trailing 4, last baseline 5.
        description.alignment = alignment.rawValue
        description.marginsRelative = isLayoutMarginsRelativeArrangement
        description.baselineRelative = isBaselineRelativeArrangement
        if horizontal, alignment == .firstBaseline || alignment == .lastBaseline {
            let first = alignment == .firstBaseline
            description.withText = Set(zip(indices, arrangedSubviews).filter { entry in
                let source = entry.1.baselineSource(first: first)
                return source !== entry.1 || source.textBaselines(in: source.bounds.size) != nil
            }.map(\.0))
        }
        // The system's space between baselines is that of a constraint between them, which goes by the fonts.
        func resolved(_ value: CGFloat, after index: Int) -> Double {
            guard value == UIStackView.spacingUseSystem else { return Double(value) }
            guard !horizontal, isBaselineRelativeArrangement, let next = arrangedSubviews[(index + 1)...].first(where: { !$0.isHidden }) else {
                return StackArrangement.systemSpacing
            }
            return Double(UIView._compatSpacing(from: arrangedSubviews[index], attribute: 11, to: next, attribute: 12, multiplier: 1))
        }
        description.spacingAfter = arrangedSubviews.enumerated().map { index, view in
            resolved(customSpacing(after: view) == UIStackView.spacingUseDefault ? spacing : customSpacing(after: view), after: index)
        }
        if spacing != UIStackView.spacingUseSystem { description.spacing = Double(spacing) }
        description.hidden = Set(zip(indices, arrangedSubviews).filter { $0.1.isHidden }.map { $0.0 })
        description.intrinsicLengths = arrangedSubviews.map { view in
            let size = view.intrinsicContentSize
            let length = horizontal ? size.width : size.height
            return length >= 0 ? Double(length) : nil
        }
        return description
    }
}
