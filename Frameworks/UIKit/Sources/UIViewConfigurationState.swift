import UIKitPrivate
import Foundation

@objc @implementation
extension __UIViewConfigurationState {
    @nonobjc final var stateTraits: UITraitCollection?
    @nonobjc final var custom: [String: Any] = [:]
    @nonobjc final var flags = StateFlags()

    /// Makes a state with a trait collection and every flag off.
    @objc(initWithTraitCollection:) public required init(traitCollection: UITraitCollection) {
        stateTraits = traitCollection
        super.init()
    }

    /// Makes a state with every flag off and no traits; the current ones stand in until it is given some.
    /// QUIRK: such a state cannot be copied, nor read back from an archive; observed on Mac Catalyst 27.0, pinned by
    /// runMadeConfigurationTests.
    @objc override init() {
        super.init()
    }

    /// Reads the traits, the flags and the custom states; an archive with no traits gives no state.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        stateTraits = coder.decodeObject(of: UITraitCollection.self, forKey: "traitCollection")
        guard stateTraits != nil else { return nil }
        custom = coder.decodedCustomStates()
        flags.disabled = coder.decodeBool(forKey: "disabled")
        flags.highlighted = coder.decodeBool(forKey: "highlighted")
        flags.selected = coder.decodeBool(forKey: "selected")
        flags.focused = coder.decodeBool(forKey: "focused")
        flags.pinned = coder.decodeBool(forKey: "pinned")
        guard self is __UICellConfigurationState else { return }
        flags.editing = coder.decodeBool(forKey: "editing")
        flags.expanded = coder.decodeBool(forKey: "expanded")
        flags.swiped = coder.decodeBool(forKey: "swiped")
        flags.reordering = coder.decodeBool(forKey: "reordering")
        flags.dragState = coder.decodeInteger(forKey: "cellDragState")
        flags.dropState = coder.decodeInteger(forKey: "cellDropState")
    }

    /// Writes the traits, the flags and the custom states.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(stateTraits, forKey: "traitCollection")
        coder.encodeCustomStates(custom)
        coder.encode(flags.disabled, forKey: "disabled")
        coder.encode(flags.highlighted, forKey: "highlighted")
        coder.encode(flags.selected, forKey: "selected")
        coder.encode(flags.focused, forKey: "focused")
        coder.encode(flags.pinned, forKey: "pinned")
        guard self is __UICellConfigurationState else { return }
        coder.encode(flags.editing, forKey: "editing")
        coder.encode(flags.expanded, forKey: "expanded")
        coder.encode(flags.swiped, forKey: "swiped")
        coder.encode(flags.reordering, forKey: "reordering")
        coder.encode(flags.dragState, forKey: "cellDragState")
        coder.encode(flags.dropState, forKey: "cellDropState")
    }

    /// The traits and what is on, as in `<UIViewConfigurationState: 0x…; traitCollection = …; Selected>`.
    /// QUIRK: the class has its Objective-C name and the flags come in this order; observed on Mac Catalyst 27.0,
    /// pinned by runMadeConfigurationTests.
    @objc public override var description: String {
        configurationStateDescription(self, traits: stateTraits, flags.names, custom: custom)
    }

    /// States can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A copy of the same class with the same traits, flags and custom states.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        guard let stateTraits else { return raiseForStateWithoutTraits(self) }
        let made = type(of: self).init(traitCollection: stateTraits)
        made.flags = flags
        made.custom = custom
        return made
    }

    /// States are equal when their class, traits, flags and custom states are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? __UIViewConfigurationState, type(of: other) == type(of: self) else { return false }
        return other.flags == flags && other.stateTraits == stateTraits
            && NSDictionary(dictionary: other.custom).isEqual(to: custom)
    }

    /// A hash that agrees with equality.
    @objc public override var hash: Int { flags.hashValue }

    /// The view's traits.
    @objc var traitCollection: UITraitCollection {
        get { stateTraits ?? UITraitCollection.current }
        set { stateTraits = newValue }
    }

    /// The getter of `disabled`.
    @objc(isDisabled) final func disabledGetter() -> Bool { flags.disabled }
    /// Whether the view is disabled.
    @objc(disabled) var isDisabled: Bool {
        get { flags.disabled }
        set { flags.disabled = newValue }
    }

    /// The getter of `highlighted`.
    @objc(isHighlighted) final func highlightedGetter() -> Bool { flags.highlighted }
    /// Whether the view is highlighted.
    @objc(highlighted) var isHighlighted: Bool {
        get { flags.highlighted }
        set { flags.highlighted = newValue }
    }

    /// The getter of `selected`.
    @objc(isSelected) final func selectedGetter() -> Bool { flags.selected }
    /// Whether the view is selected.
    @objc(selected) var isSelected: Bool {
        get { flags.selected }
        set { flags.selected = newValue }
    }

    /// The getter of `focused`.
    @objc(isFocused) final func focusedGetter() -> Bool { flags.focused }
    /// Whether the view is focused.
    @objc(focused) var isFocused: Bool {
        get { flags.focused }
        set { flags.focused = newValue }
    }

    /// The getter of `pinned`.
    @objc(isPinned) final func pinnedGetter() -> Bool { flags.pinned }
    /// Whether the view is pinned.
    @objc(pinned) var isPinned: Bool {
        get { flags.pinned }
        set { flags.pinned = newValue }
    }

    /// The app's own state under a key, or nil.
    @objc(customStateForKey:) func customState(forKey key: UIConfigurationStateCustomKey) -> Any? { custom[key.rawValue] }

    /// Sets the app's own state under a key; nil takes it away.
    @objc(setCustomState:forKey:) func setCustom(_ customState: Any?, forKey key: UIConfigurationStateCustomKey) {
        custom[key.rawValue] = customState
    }

    /// The app's own state under a key, by subscript.
    @objc subscript(key: UIConfigurationStateCustomKey) -> Any? {
        get { custom[key.rawValue] }
        set { custom[key.rawValue] = newValue }
    }
}

@objc @implementation
extension __UICellConfigurationState {
    /// It reads secure archives too, which Foundation asks each class that has an initializer for archives to say.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// The getter of `editing`.
    @objc(isEditing) final func editingGetter() -> Bool { flags.editing }
    /// Whether the cell is editing.
    @objc(editing) var isEditing: Bool {
        get { flags.editing }
        set { flags.editing = newValue }
    }

    /// The getter of `expanded`.
    @objc(isExpanded) final func expandedGetter() -> Bool { flags.expanded }
    /// Whether the cell is expanded.
    @objc(expanded) var isExpanded: Bool {
        get { flags.expanded }
        set { flags.expanded = newValue }
    }

    /// The getter of `swiped`.
    @objc(isSwiped) final func swipedGetter() -> Bool { flags.swiped }
    /// Whether the cell is swiped open.
    @objc(swiped) var isSwiped: Bool {
        get { flags.swiped }
        set { flags.swiped = newValue }
    }

    /// The getter of `reordering`.
    @objc(isReordering) final func reorderingGetter() -> Bool { flags.reordering }
    /// Whether the cell is being reordered.
    @objc(reordering) var isReordering: Bool {
        get { flags.reordering }
        set { flags.reordering = newValue }
    }

    /// Where the cell is in a drag.
    @objc var cellDragState: __UICellConfigurationDragState {
        get { __UICellConfigurationDragState(rawValue: flags.dragState) ?? .none }
        set { flags.dragState = newValue.rawValue }
    }

    /// Where the cell is in a drop.
    @objc var cellDropState: __UICellConfigurationDropState {
        get { __UICellConfigurationDropState(rawValue: flags.dropState) ?? .none }
        set { flags.dropState = newValue.rawValue }
    }
}

/// The flags of a configuration state; the cell flags are unused in a view's state.
struct StateFlags: Hashable {
    var disabled = false
    var highlighted = false
    var selected = false
    var focused = false
    var pinned = false
    var editing = false
    var expanded = false
    var swiped = false
    var reordering = false
    var dragState = 0
    var dropState = 0

    /// What a state's description says of the flags that are on.
    var names: [String] {
        let on = [(disabled, "Disabled"), (highlighted, "Highlighted"), (selected, "Selected"), (focused, "Focused"), (pinned, "Pinned"),
                  (editing, "Editing"), (expanded, "Expanded"), (swiped, "Swiped"), (reordering, "Reordering")]
        var names = on.filter(\.0).map(\.1)
        let drag = ["", "Lifting", "Dragging"], drop = ["", "Not Targeted", "Targeted"]
        if drag.indices.contains(dragState), dragState != 0 { names.append("cellDragState = \(drag[dragState])") }
        if drop.indices.contains(dropState), dropState != 0 { names.append("cellDropState = \(drop[dropState])") }
        return names
    }
}

/// Raises for the copy of a state that `init` made and that was given no traits; the state itself stands in for the copy.
func raiseForStateWithoutTraits(_ state: NSObject) -> NSObject {
    NSException(name: .internalInconsistencyException,
                reason: "A \(NSStringFromClass(type(of: state))) with no trait collection cannot be copied; make it with initWithTraitCollection:.",
                userInfo: nil).raise()
    return state
}

/// A configuration state's description: its traits, its other values and the program's own.
func configurationStateDescription(_ state: NSObject, traits: UITraitCollection?, _ values: [String], custom: [String: Any]) -> String {
    var parts = ["traitCollection = \(traits?.description ?? "(null)")"] + values
    if !custom.isEmpty { parts.append("Custom = \((custom as NSDictionary).description)") }
    return "<\(NSStringFromClass(type(of: state))): \(addressText(state)); \(parts.joined(separator: "; "))>"
}

extension NSCoder {
    /// Writes a configuration state's custom states, or nil for none.
    /// QUIRK: a secure archive has none of them, whatever their values, and a secure coder reads none from an archive that
    /// has; observed on Mac Catalyst 27.0, pinned by runMadeConfigurationTests.
    @nonobjc func encodeCustomStates(_ custom: [String: Any]) {
        guard !requiresSecureCoding else { return }
        encode(custom.isEmpty ? nil : NSMutableDictionary(dictionary: custom), forKey: "customStates")
    }

    /// The custom states written; none when the coder is secure.
    @nonobjc func decodedCustomStates() -> [String: Any] {
        requiresSecureCoding ? [:] : decodeObject(forKey: "customStates") as? [String: Any] ?? [:]
    }
}

extension UIView {
    /// The view's traits, or the current ones while the view has none; configuration states and
    /// layout environments start from them.
    @nonobjc var _stateTraits: UITraitCollection {
        let traits = perform(#selector(getter: UITraitEnvironment.traitCollection))?.takeUnretainedValue()
        return traits as? UITraitCollection ?? UITraitCollection.current
    }
}
