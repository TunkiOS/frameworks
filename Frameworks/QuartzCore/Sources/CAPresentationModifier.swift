import Foundation
import QuartzCorePrivate

@objc @implementation
extension CAPresentationModifier {
    @nonobjc private var modifier: PresentationModifierState?
    @nonobjc private var groupObject: CAPresentationModifierGroup?

    /// Makes a modifier that shows at once.
    @objc(initWithKeyPath:initialValue:additive:) convenience init(keyPath: String, initialValue: Any?, additive: Bool) {
        self.init(keyPath: keyPath, initialValue: initialValue, additive: additive, group: nil)
    }

    /// Makes a modifier that shows when its group is flushed.
    @objc(initWithKeyPath:initialValue:additive:group:) convenience init(keyPath: String, initialValue: Any?, additive: Bool, group: CAPresentationModifierGroup?) {
        self.init(keyPath: keyPath, initialValue: initialValue, initialVelocity: nil, additive: additive,
                  preferredFrameRateRangeMaximum: 0, group: group)
    }

    /// Makes a modifier in a group.
    @objc(initWithKeyPath:initialValue:initialVelocity:additive:preferredFrameRateRangeMaximum:group:)
    init(keyPath: String, initialValue: Any?, initialVelocity: Any?, additive: Bool, preferredFrameRateRangeMaximum maximum: Int, group: CAPresentationModifierGroup?) {
        super.init()
        modifier = PresentationModifierState(keyPath: keyPath, value: initialValue, additive: additive, group: group?.groupState)
        groupObject = group
    }

    /// The layer's key path the value is for.
    @objc var keyPath: String { modifier?.keyPath ?? "" }

    /// Whether the modifier takes part in presenting.
    @objc(enabled) var isEnabled: Bool {
        @objc(isEnabled) get { modifier?.enabled ?? false }
        @objc(setEnabled:) set { modifier?.enabled = newValue }
    }

    /// Whether the value is added to the layer's own.
    @objc var additive: Bool { modifier?.additive ?? false }

    /// The group the modifier is in.
    @objc var group: CAPresentationModifierGroup? { groupObject }

    /// The value last set.
    @objc var value: Any? { modifier?.value }

    /// Sets the value to show.
    @objc(setValue:) func setValue(_ value: Any?) { modifier?.setValue(value) }

    /// Sets the value to show.
    @objc(setValue:velocity:) func setValue(_ value: Any?, velocity: Any?) { modifier?.setValue(value) }

    @nonobjc final var state: PresentationModifierState? { modifier }
}

@objc @implementation
extension CAPresentationModifierGroup {
    @nonobjc final var groupState = PresentationModifierGroupState()

    /// Makes an empty group.
    @objc(groupWithCapacity:) class func group(capacity: UInt) -> CAPresentationModifierGroup {
        let group = CAPresentationModifierGroup()
        group.groupState.capacity = Int(capacity)
        return group
    }

    /// How many modifiers are in the group.
    @objc var count: UInt { UInt(groupState.count) }
    /// How many the group was made to hold.
    @objc var capacity: UInt { UInt(groupState.capacity) }
    /// Whether flushing may wait for the next frame.
    @objc var updatesAsynchronously: Bool {
        get { groupState.updatesAsynchronously }
        set { groupState.updatesAsynchronously = newValue }
    }

    /// Shows the values set on the group's modifiers.
    @objc func flush() { groupState.flush() }
    @objc(flushWithTargetTime:) func flush(withTargetTime time: CFTimeInterval) { groupState.flush() }
    @objc func flushLocally() { groupState.flush() }
    @objc(flushLocallyWithTargetTime:) func flushLocally(withTargetTime time: CFTimeInterval) { groupState.flush() }
    @objc func flushWithTransaction() { groupState.flush() }
    @objc(flushWithTransactionAndTargetTime:) func flush(withTransactionAndTargetTime time: CFTimeInterval) { groupState.flush() }
}

@objc(CAPresentationModifierSupport) @implementation
extension CALayer {
    /// Puts a modifier on the layer.
    @objc(addPresentationModifier:) func add(_ modifier: CAPresentationModifier) {
        guard let state = modifier.state else { return }
        addModifier(state)
    }

    /// Takes a modifier off the layer.
    @objc(removePresentationModifier:) func remove(_ modifier: CAPresentationModifier) {
        guard let state = modifier.state else { return }
        removeModifier(state)
    }
}
