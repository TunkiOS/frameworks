import Foundation
import UIKit
import QuartzCore

// Pointer, hover and focus values made with a plain `init`, and how such values describe themselves and compare. Every answer
// was given by the system's UIKit on Mac Catalyst 27.0.

private func name(_ name: String) -> NSObject.Type { NSClassFromString(name) as! NSObject.Type }
private func isNil(_ object: NSObject, _ keys: String...) -> Bool { keys.allSatisfy { object.value(forKey: $0) == nil } }
private func copied(_ object: NSObject) -> NSObject { object.copy() as! NSObject }
private func send(_ target: AnyObject, _ selector: String) -> NSObject { target.perform(NSSelectorFromString(selector))!.takeUnretainedValue() as! NSObject }

private final class NamedHover: UIHoverStyle {}

@MainActor func runMadePointerTests() {
    // Regions.
    let region = plainlyMade(UIPointerRegion.self), latched = plainlyMade(UIPointerRegion.self)
    latched.latchingAxes = .horizontal
    check(region.rect == .zero && isNil(region, "identifier") && region.isEqual(plainlyMade(UIPointerRegion.self)) && region.isEqual(copied(region)), "an empty region")
    check(!region.isEqual(latched) && copied(latched).isEqual(latched), "regions are told apart by their latching axes")
    check(region.description.hasSuffix("; rect = (0 0; 0 0)>") && latched.description.hasSuffix("; rect = (0 0; 0 0); latchingAxes = (horizontal)>"), "and describe them: \(latched)")

    // Shapes.
    let shape = name("UIPointerShape").init(), type = name("UIPointerShape")
    typealias Rounded = @convention(c) (AnyClass, Selector, CGRect, CGFloat) -> NSObject
    typealias Plain = @convention(c) (AnyClass, Selector, CGRect) -> NSObject
    typealias Beam = @convention(c) (AnyClass, Selector, CGFloat, UInt) -> NSObject
    func method<Function>(_ selector: String, _: Function.Type) -> (Function, Selector) {
        let selector = NSSelectorFromString(selector)
        return (unsafeBitCast(type.method(for: selector), to: Function.self), selector)
    }
    let (rounded, roundedName) = method("shapeWithRoundedRect:cornerRadius:", Rounded.self)
    let (plain, plainName) = method("shapeWithRoundedRect:", Plain.self)
    let (beam, beamName) = method("beamWithPreferredLength:axis:", Beam.self)
    check(shape.isEqual(rounded(type, roundedName, .zero, 0)) && !shape.isEqual(plain(type, plainName, .zero)) && shape.isEqual(copied(shape)), "an empty shape has square corners")
    check(shape.description.hasSuffix("; rect = (0 0; 0 0)>"), "and says its rectangle: \(shape)")
    check(rounded(type, roundedName, CGRect(x: 1.5, y: 2, width: 3, height: 4), 3).description.hasSuffix("; rect = (1.5 2; 3 4); cornerRadius = 3>"), "a radius is described")
    check(beam(type, beamName, 4.5, 2).description.hasSuffix("; beamLength = 4.5 (vertical)>"), "and a beam")

    // Accessories.
    let accessory = plainlyMade(UIPointerAccessory.self), turned = plainlyMade(UIPointerAccessory.self)
    turned.orientationMatchesAngle = true
    check(isNil(accessory, "shape") && accessory.isEqual(plainlyMade(UIPointerAccessory.self)) && !accessory.isEqual(turned), "an accessory without a shape")
    check(copied(turned) !== turned && copied(turned).isEqual(turned) && isNil(copied(turned), "shape"), "and its copy")

    // Effects.
    let effects = ["UIPointerEffect", "UIPointerHighlightEffect", "UIPointerLiftEffect", "UIPointerHoverEffect"].map { name($0).init() }
    for effect in effects {
        check(isNil(effect, "preview") && copied(effect) !== effect && copied(effect).isEqual(effect), "\(Swift.type(of: effect)) on no view, and its copy")
    }
    check(effects.dropFirst().allSatisfy { effects[0].isEqual($0) && !$0.isEqual(effects[0]) }, "a plain effect is equal to one of a subclass, and not the other way round")
    let hover = name("UIPointerHoverEffect").init(), other = name("UIPointerHoverEffect").init()
    check(hover.value(forKey: "prefersScaledContent") as? Bool == true && hover.value(forKey: "prefersShadow") as? Bool == false && hover.value(forKey: "preferredTintMode") as? Int == 1,
          "a hover effect tints and grows the view")
    other.setValue(true, forKey: "prefersShadow")
    check(!hover.isEqual(other), "hover effects compare what they prefer")

    // Pointer styles.
    let style = plainlyMade(UIPointerStyle.self)
    check(style.isEqual(UIPointerStyle.hidden()) && style.description.hasSuffix("; type = hidden>"), "a style made with init hides the pointer")
    for each in [style, UIPointerStyle.hidden(), UIPointerStyle.system()] { check(isNil(each, "accessories", "effect", "shape"), "and has no accessories, effect or shape") }

    // Hover styles.
    let automatic = plainlyMade(UIHoverStyle.self)
    check(automatic.isEnabled && automatic.isEqual(send(UIHoverStyle.self, "automaticStyle")) && automatic.isEqual(copied(automatic)) && isNil(automatic, "shape"), "a hover style is automatic")
    check(automatic.description.hasSuffix(">; effect: UIHoverAutomaticEffect(), shape: nil, enabled: true"), "and says so: \(automatic)")
    automatic.isEnabled = false
    check(automatic.description.hasSuffix("enabled: false") && !automatic.isEqual(plainlyMade(UIHoverStyle.self)), "or that it is off")
    check(plainlyMade(NamedHover.self).isEnabled, "a subclass is made as well")
    for name in ["UIHoverAutomaticEffect", "UIHoverHighlightEffect", "UIHoverLiftEffect"].map(name) {
        let made = name.init(), shared = send(name, "effect")
        check(shared === send(name, "effect") && Swift.type(of: shared) == name, "\(name) has one effect it hands out")
        check(made !== shared && !made.isEqual(shared) && copied(made) === made, "one made with init is another, and its own copy")
        let one = plainlyMade(UIHoverStyle.self), two = plainlyMade(UIHoverStyle.self)
        one.setValue(made, forKey: "effect")
        two.setValue(shared, forKey: "effect")
        check(one.isEqual(two) && one.description.contains("effect: \(name.description())(),"), "yet styles with either are equal")
    }
    let view = UIView()
    view.hoverStyle = plainlyMade(UIHoverStyle.self)
    check(view.hoverStyle?.isEnabled == true, "a view takes the style")

    // Focus.
    let effect = plainlyMade(UIFocusEffect.self), halo = plainlyMade(UIFocusHaloEffect.self)
    check(copied(effect) === effect && !effect.isEqual(plainlyMade(UIFocusEffect.self)), "a focus effect is equal to itself only")
    check(halo.containerView == nil && halo.referenceView == nil && halo.position == .automatic && copied(halo) === halo, "a halo without an outline")
    check(halo.isEqual(plainlyMade(UIFocusHaloEffect.self)) && halo.isEqual(send(UIFocusHaloEffect.self, "effect")) && !halo.isEqual(UIFocusHaloEffect.effect(rect: .zero)), "is equal to another, and to none with an outline")
    view.focusEffect = halo
    check(view.focusEffect === halo, "and a view takes it")
    let hint = plainlyMade(UIFocusMovementHint.self)
    check(hint.movementDirection == .zero && hint.rotation == .zero && hint.translation == .zero, "a hint of no direction")
    check(abs(hint.perspectiveTransform.m34 + 1 / 900) < 1e-9 && CATransform3DEqualToTransform(hint.interactionTransform, hint.perspectiveTransform), "is seen from 900 points away")
    check(copied(hint) !== hint && !copied(hint).isEqual(hint), "and a copy is another hint")
}
