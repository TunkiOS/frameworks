import Foundation
import SpriteKitPrivate
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif
#if canImport(CoreImage)
import CoreImage
#endif

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
typealias PlatformColor = NSColor
#else
typealias PlatformColor = UIColor
#endif

/// The red, green, blue and alpha of a color in the device-independent sRGB space.
private func components(of color: PlatformColor) -> (red: Float, green: Float, blue: Float, alpha: Float) {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    #if canImport(AppKit) && !targetEnvironment(macCatalyst)
    // Looked up by selector: the color is converted to an RGB space when it can be, and read as it is otherwise.
    let convert = NSSelectorFromString("colorUsingColorSpaceName:")
    let converted = color.responds(to: convert)
        ? (color.perform(convert, with: "NSCalibratedRGBColorSpace")?.takeUnretainedValue() as? PlatformColor) ?? color
        : color
    converted.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    #else
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    #endif
    return (Float(red), Float(green), Float(blue), Float(alpha))
}

private func code(_ direction: SKTransitionDirection) -> TransitionDirectionCode {
    TransitionDirectionCode(rawValue: direction.rawValue) ?? .up
}

@objc @implementation
extension SKTransition {
    /// The style, duration and pause flags shared with the other runtime's adapter.
    @nonobjc fileprivate var style = TransitionStyle(.crossFade, duration: 0)
    /// The engine transition that draws this one.
    @nonobjc final var engineTransition: SpriteGraph.Transition { MainActor.assumeIsolated { style.engine } }
    /// The Core Image filter of a filter transition, kept for the caller.
    @nonobjc fileprivate var filter: AnyObject?

    @nonobjc private static func make(_ kind: TransitionStyle.Kind, _ seconds: TimeInterval) -> SKTransition {
        let transition = SKTransition()
        transition.style = TransitionStyle(kind, duration: seconds)
        return transition
    }

    class func crossFade(withDuration sec: TimeInterval) -> SKTransition { make(.crossFade, sec) }
    class func fade(withDuration sec: TimeInterval) -> SKTransition { make(.fade(red: 0, green: 0, blue: 0, alpha: 1), sec) }
    @objc(fadeWithColor:duration:) class func fade(with color: PlatformColor, duration sec: TimeInterval) -> SKTransition {
        let c = components(of: color)
        return make(.fade(red: c.red, green: c.green, blue: c.blue, alpha: c.alpha), sec)
    }
    class func flipHorizontal(withDuration sec: TimeInterval) -> SKTransition { make(.flipHorizontal, sec) }
    class func flipVertical(withDuration sec: TimeInterval) -> SKTransition { make(.flipVertical, sec) }
    @objc(revealWithDirection:duration:) class func reveal(with direction: SKTransitionDirection, duration sec: TimeInterval) -> SKTransition {
        make(.reveal(code(direction)), sec)
    }
    @objc(moveInWithDirection:duration:) class func moveIn(with direction: SKTransitionDirection, duration sec: TimeInterval) -> SKTransition {
        make(.moveIn(code(direction)), sec)
    }
    @objc(pushWithDirection:duration:) class func push(with direction: SKTransitionDirection, duration sec: TimeInterval) -> SKTransition {
        make(.push(code(direction)), sec)
    }
    class func doorsOpenHorizontal(withDuration sec: TimeInterval) -> SKTransition { make(.doorsOpenHorizontal, sec) }
    class func doorsOpenVertical(withDuration sec: TimeInterval) -> SKTransition { make(.doorsOpenVertical, sec) }
    class func doorsCloseHorizontal(withDuration sec: TimeInterval) -> SKTransition { make(.doorsCloseHorizontal, sec) }
    class func doorsCloseVertical(withDuration sec: TimeInterval) -> SKTransition { make(.doorsCloseVertical, sec) }
    class func doorway(withDuration sec: TimeInterval) -> SKTransition { make(.doorway, sec) }

    #if canImport(CoreImage)
    /// The engine has no Core Image, so a filter transition cross-fades and keeps its filter.
    @objc(transitionWithCIFilter:duration:) convenience init(ciFilter filter: CIFilter, duration sec: TimeInterval) {
        self.init()
        style = TransitionStyle(.crossFade, duration: sec)
        self.filter = filter
    }
    #endif

    var pausesIncomingScene: Bool {
        get { style.pausesIncomingScene }
        set { style.pausesIncomingScene = newValue }
    }

    var pausesOutgoingScene: Bool {
        get { style.pausesOutgoingScene }
        set { style.pausesOutgoingScene = newValue }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKTransition()
        copy.style = style
        copy.filter = filter
        return copy
    }
}
