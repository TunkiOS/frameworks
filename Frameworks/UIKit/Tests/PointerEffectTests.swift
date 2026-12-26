import Foundation
import UIKit

// The pointer over views with pointer interactions, hover styles and tool tips, moved by hover events.

private final class Regions: NSObject, UIPointerInteractionDelegate {
    let name: String
    var log: (String) -> Void = { _ in }
    var style: ((UIView) -> UIPointerStyle?)?
    var gives = true
    init(_ name: String) { self.name = name }
    func pointerInteraction(_ interaction: UIPointerInteraction, regionFor request: UIPointerRegionRequest, defaultRegion: UIPointerRegion) -> UIPointerRegion? {
        gives && defaultRegion.rect.contains(request.location) ? defaultRegion : nil
    }
    func pointerInteraction(_ interaction: UIPointerInteraction, styleFor region: UIPointerRegion) -> UIPointerStyle? { interaction.view.flatMap { style?($0) } }
    func pointerInteraction(_ interaction: UIPointerInteraction, willEnter region: UIPointerRegion, animator: any UIPointerInteractionAnimating) { log("enter \(name)") }
    func pointerInteraction(_ interaction: UIPointerInteraction, willExit region: UIPointerRegion, animator: any UIPointerInteractionAnimating) { log("exit \(name)") }
}

private final class Tips: NSObject, UIToolTipInteractionDelegate {
    func toolTipInteraction(_ interaction: UIToolTipInteraction, configurationAt point: CGPoint) -> UIToolTipConfiguration? {
        point.x < 50 ? UIToolTipConfiguration.configuration(toolTip: "Left", in: CGRect(x: 0, y: 0, width: 50, height: 40)) : nil
    }
}

@MainActor func runPointerEffectTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.windowLevel = .alert
    window.makeKeyAndVisible()
    defer { window.isHidden = true }
    var time: TimeInterval = 90_000
    let touch = PointerTouch()
    func hover(_ x: CGFloat, _ y: CGFloat, _ phase: UITouch.Phase = .regionMoved) {
        time += 0.1
        touch._compatUpdate(with: phase, windowLocation: CGPoint(x: x, y: y), timestamp: time)
        window.sendEvent(UIEvent._compatHover(with: touch, distance: 0))
    }
    /// What is over the window's views.
    let ground = UIView(frame: window.bounds)
    ground.backgroundColor = .white
    window.addSubview(ground)
    func over() -> UIView? { window.subviews.last === ground ? nil : window.subviews.last }

    // The interaction nearest to the front that gives a region has the pointer.
    var log: [String] = []
    let outer = UIView(frame: CGRect(x: 20, y: 20, width: 120, height: 100)), inner = UIView(frame: CGRect(x: 10, y: 10, width: 40, height: 40))
    ground.addSubview(outer)
    outer.addSubview(inner)
    let outerRegions = Regions("outer"), innerRegions = Regions("inner")
    outerRegions.log = { log.append($0) }
    innerRegions.log = { log.append($0) }
    let outerPointer = UIPointerInteraction(delegate: outerRegions), innerPointer = UIPointerInteraction(delegate: innerRegions)
    outer.addInteraction(outerPointer)
    inner.addInteraction(innerPointer)
    hover(100, 100, .regionEntered)
    check(log == ["enter outer"], "hovering takes the pointer into a region: \(log)")
    hover(50, 50)
    hover(52, 50)
    check(log == ["enter outer", "exit outer", "enter inner"], "a view in front takes it: \(log)")
    log = []
    innerRegions.gives = false
    hover(53, 50)
    check(log == ["exit inner", "enter outer"], "unless it gives no region: \(log)")
    log = []
    hover(250, 250)
    check(log == ["exit outer"], "and it leaves")
    hover(100, 100)
    hover(100, 100, .regionExited)
    check(log.suffix(2) == ["enter outer", "exit outer"], "also with the window: \(log)")
    hover(100, 100)
    outerPointer.isEnabled = false
    check(log.last == "exit outer", "an interaction turned off loses it")
    outerPointer.isEnabled = true

    // Effects are drawn over the view.
    outerRegions.style = { UIPointerStyle(effect: .highlight(UITargetedPreview(view: $0)), shape: nil) }
    hover(250, 250)
    check(over() == nil, "nothing shows beside the view")
    hover(100, 100)
    check(over()?.frame == CGRect(x: 20, y: 20, width: 120, height: 100) && over()?.isUserInteractionEnabled == false, "a highlight is over the view: \(String(describing: over()))")
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    func picture() -> UIImage { UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true) } }
    var image = picture()
    check(pixel(image, 100, 100)[0] < 250 && pixel(image, 100, 126)[0] > 252 && pixel(image, 21, 21)[0] > 252, "it darkens the view, in a rounded shape")
    hover(250, 250)
    check(pixel(picture(), 100, 100)[0] > 252, "and goes with the pointer")
    outerRegions.style = { UIPointerStyle(effect: .lift(UITargetedPreview(view: $0)), shape: .roundedRect(CGRect(x: 30, y: 30, width: 50, height: 60))) }
    hover(100, 100)
    check(over()?.frame == CGRect(x: 30, y: 30, width: 50, height: 60), "a shape is in the superview's coordinates")
    image = picture()
    check(pixel(image, 55, 94)[0] < 250, "a lifted view has a shadow under it: \(pixel(image, 55, 94))")
    outerRegions.style = { UIPointerStyle(effect: .hover(UITargetedPreview(view: $0), preferredTintMode: .none, prefersShadow: false, prefersScaledContent: false), shape: nil) }
    outerPointer.invalidate()
    hover(250, 250)
    hover(100, 100)
    check(over() == nil, "a hover effect without a tint, a shadow or a larger view shows nothing")

    // A view that grows is shown by a copy, larger about its middle, and not itself.
    outer.backgroundColor = .red
    inner.backgroundColor = .blue
    outer.alpha = 0.5
    hover(250, 250)
    image = picture()
    check(pixel(image, 17, 70)[1] > 252 && pixel(image, 31, 31)[2] > 200, "before, the view has its size")
    outerRegions.style = { UIPointerStyle(effect: .hover(UITargetedPreview(view: $0), preferredTintMode: .none, prefersShadow: false), shape: nil) }
    outerPointer.invalidate()
    hover(100, 100)
    image = picture()
    check(over() != nil && pixel(image, 17, 70)[1] < 140 && pixel(image, 142, 70)[1] < 140 && pixel(image, 13, 70)[1] > 252, "a view under the pointer is larger: \(pixel(image, 17, 70))")
    check(abs(pixel(image, 80, 100)[1] - 128) < 4, "and there once: \(pixel(image, 80, 100))")
    inner.backgroundColor = .green
    check(pixel(picture(), 50, 50)[1] > 180, "the copy follows the view")
    check(outer.frame == CGRect(x: 20, y: 20, width: 120, height: 100) && !outer.isHidden, "whose own place stays")
    hover(250, 250)
    image = picture()
    check(pixel(image, 17, 70)[1] > 252 && abs(pixel(image, 80, 100)[1] - 128) < 4, "and it is back without the pointer")
    outer.removeFromSuperview()

    // Observed: a button's own interaction, and a hover style's.
    let button = UIButton(type: .system)
    button.frame = CGRect(x: 100, y: 200, width: 80, height: 40)
    ground.addSubview(button)
    func pointers(_ view: UIView) -> Int { view.interactions.filter { $0 is UIPointerInteraction }.count }
    check(pointers(button) == 0, "a button has no pointer interaction at first")
    button.isPointerInteractionEnabled = true
    check(pointers(button) == 1, "and one when it is enabled")
    hover(140, 220)
    check(over()?.frame == button.frame, "its effect is over the button")
    var asked = 0
    button.pointerStyleProvider = { button, effect, shape in
        asked += 1
        return UIPointerStyle(effect: effect, shape: .roundedRect(button.frame.insetBy(dx: -5, dy: -5)))
    }
    hover(250, 250)
    hover(140, 220)
    check(asked == 1 && over()?.frame == button.frame.insetBy(dx: -5, dy: -5), "a provider gives the style")
    button.isPointerInteractionEnabled = false
    check(pointers(button) == 0 && over() == nil, "and none when it is disabled")
    check(button.pointerStyleProvider != nil, "which keeps the provider")

    // Observed: a provider turns the interaction on, and nil leaves it as it is.
    let provided = UIButton(type: .system)
    provided.frame = button.frame
    provided.pointerStyleProvider = nil
    check(!provided.isPointerInteractionEnabled && pointers(provided) == 0, "no provider turns nothing on")
    ground.addSubview(provided)
    provided.pointerStyleProvider = { button, effect, _ in UIPointerStyle(effect: effect, shape: .roundedRect(button.frame.insetBy(dx: -3, dy: -3))) }
    check(provided.isPointerInteractionEnabled && pointers(provided) == 1, "a provider turns the interaction on")
    hover(250, 250)
    hover(140, 220)
    check(over()?.frame == button.frame.insetBy(dx: -3, dy: -3), "and its style shows")
    provided.pointerStyleProvider = nil
    check(provided.isPointerInteractionEnabled, "which stays on without it")
    provided.removeFromSuperview()
    hover(250, 250)
    button.hoverStyle = UIHoverStyle(effect: .highlight, shape: .capsule)
    check(pointers(button) == 1, "a hover style adds a pointer interaction")
    hover(140, 221)
    check(over()?.frame == button.frame, "and shows under the pointer")
    button.hoverStyle?.isEnabled = false
    hover(250, 250)
    hover(140, 220)
    check(over() == nil, "a disabled style shows nothing")
    button.hoverStyle = nil
    check(pointers(button) == 0, "a view without a style has no interaction")

    // Tool tips.
    func text() -> String? { over()?.subviews.compactMap { ($0 as? UILabel)?.text }.first }
    button.toolTip = "Tip"
    hover(120, 220)
    UIApplication.shared._compatAdvanceTime(to: time + 0.5)
    check(over() == nil, "a tip waits")
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    check(text() == "Tip" && over().map { $0.frame.minY > 220 && window.bounds.contains($0.frame) } == true, "for the pointer to be still")
    time += 2
    hover(130, 220)
    check(text() == "Tip", "it stays while the pointer is over the control")
    hover(250, 100)
    check(over() == nil, "and goes when it leaves")
    hover(120, 220)
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    time += 2
    fingerTap(window, CGPoint(x: 10, y: 290), at: time)
    check(over() == nil, "or when something is touched")
    // A control in front has its own tip.
    let front = UIButton(frame: CGRect(x: 40, y: 0, width: 40, height: 40))
    front.toolTip = "Front"
    button.addSubview(front)
    time += 2
    hover(120, 220)
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    check(text() == "Tip", "the tip of the control behind")
    time += 2
    hover(160, 220)
    check(over() == nil, "goes over one in front with a tip")
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    check(text() == "Front", "whose own shows: \(text() ?? "none")")
    time += 2
    hover(120, 220)
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    check(text() == "Tip", "and the other way")
    front.toolTip = nil
    time += 2
    hover(160, 220)
    check(text() == "Tip", "a view in front without a tip leaves it")
    front.removeFromSuperview()
    button.toolTip = nil
    let tips = Tips(), interaction = UIToolTipInteraction()
    interaction.delegate = tips
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 40))
    ground.addSubview(view)
    view.addInteraction(interaction)
    time += 2
    hover(20, 20)
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    check(text() == "Left", "a delegate gives the tip")
    time += 2
    hover(60, 20)
    check(over() == nil, "for a part of the view")
    hover(20, 20)
    UIApplication.shared._compatAdvanceTime(to: time + 1.1)
    view.removeFromSuperview()
    check(over() == nil, "a tip goes with its view")
}
