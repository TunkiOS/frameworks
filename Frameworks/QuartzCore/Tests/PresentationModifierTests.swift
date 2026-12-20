import Foundation
import QuartzCore

/// A modifier shows a value in the presentation layer, in place of the model's or added to it.
func runPresentationModifierTests() {
    let layer = CALayer()
    layer.opacity = 0.5
    layer.position = CGPoint(x: 10, y: 20)

    let replace = CAPresentationModifier(keyPath: "opacity", initialValue: NSNumber(value: 0.25), additive: false)
    check(replace.keyPath == "opacity" && !replace.additive && replace.isEnabled && replace.group == nil, "modifier settings")
    check((layer.presentation()?.opacity ?? -1) == 0.5, "nothing shows before the modifier is added")
    layer.add(replace)
    check(abs((layer.presentation()?.opacity ?? -1) - 0.25) < 1e-6, "the modifier's value replaces the layer's")
    check(layer.opacity == 0.5, "the model keeps its value")

    replace.setValue(NSNumber(value: 0.75))
    check(abs((layer.presentation()?.opacity ?? -1) - 0.75) < 1e-6, "a value set shows at once")
    replace.isEnabled = false
    check(layer.presentation()?.opacity == 0.5, "a disabled modifier shows nothing")
    replace.isEnabled = true

    let add = CAPresentationModifier(keyPath: "position.x", initialValue: NSNumber(value: 5), additive: true)
    layer.add(add)
    check(abs((layer.presentation()?.position.x ?? 0) - 15) < 1e-6, "an additive value is added to the layer's")
    check(layer.presentation()?.position.y == 20, "other values are untouched")

    layer.remove(replace)
    layer.remove(add)
    check(layer.presentation()?.opacity == 0.5 && layer.presentation()?.position.x == 10, "removed modifiers show nothing")

    // In a group, values show when the group is flushed.
    let group = CAPresentationModifierGroup.group(capacity: 2)
    check(group.count == 0 && group.capacity == 2 && group.updatesAsynchronously, "group defaults")
    let grouped = CAPresentationModifier(keyPath: "opacity", initialValue: NSNumber(value: 0.1), additive: false, group: group)
    check(group.count == 1 && grouped.group === group, "a modifier joins its group")
    layer.add(grouped)
    check(abs((layer.presentation()?.opacity ?? -1) - 0.1) < 1e-6, "the first value shows when it is added")
    grouped.setValue(NSNumber(value: 0.9))
    check(abs((layer.presentation()?.opacity ?? -1) - 0.1) < 1e-6, "a later value waits for the flush")
    group.flush()
    check(abs((layer.presentation()?.opacity ?? -1) - 0.9) < 1e-6, "and shows when the group is flushed")
}
