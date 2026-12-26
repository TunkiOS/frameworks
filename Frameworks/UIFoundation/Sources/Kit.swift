import Foundation
import CoreGraphics
import ObjectiveC

// What this framework needs of the framework above it. AppKit and UIKit both
// load this one, and it links neither: a color, the class of a list or a
// block, the context being drawn in are found by name at run time, in
// whichever of the two the process has.

enum Kit {
    /// Whether the process is UIKit's kind (iOS or Mac Catalyst) rather than AppKit's.
    static let isUIKit: Bool = {
        #if os(macOS) || targetEnvironment(macCatalyst)
        return ProcessInfo.processInfo.isMacCatalystApp
        #else
        return true
        #endif
    }()

    /// The process's color class: `UIColor` under UIKit and `NSColor` under AppKit, or the other when only it is loaded.
    static var colorClass: AnyClass? {
        let names = isUIKit ? ["UIColor", "NSColor"] : ["NSColor", "UIColor"]
        return names.lazy.compactMap { NSClassFromString($0) }.first
    }

    /// A black of some opacity in the process's color class, or nil when no color class is loaded. An `NSColor`
    /// is made in the calibrated RGB space, as the system's is.
    static func black(alpha: CGFloat) -> AnyObject? {
        guard let type = colorClass as? NSObject.Type else { return nil }
        let calibrated = NSSelectorFromString("colorWithCalibratedRed:green:blue:alpha:"), white = NSSelectorFromString("colorWithWhite:alpha:")
        if type.responds(to: calibrated) {
            typealias Make = @convention(c) (AnyObject, Selector, CGFloat, CGFloat, CGFloat, CGFloat) -> AnyObject?
            return unsafeBitCast(type.method(for: calibrated), to: Make.self)(type, calibrated, 0, 0, 0, alpha)
        }
        guard type.responds(to: white) else { return nil }
        typealias Make = @convention(c) (AnyObject, Selector, CGFloat, CGFloat) -> AnyObject?
        return unsafeBitCast(type.method(for: white), to: Make.self)(type, white, 0, alpha)
    }

    /// The Core Graphics color of a color object of either class.
    static func cgColor(of color: Any?) -> CGColor? {
        let selector = NSSelectorFromString("CGColor")
        guard let object = color as? NSObject, object.responds(to: selector) else { return nil }
        typealias Read = @convention(c) (AnyObject, Selector) -> Unmanaged<CGColor>?
        return unsafeBitCast(object.method(for: selector), to: Read.self)(object, selector)?.takeUnretainedValue()
    }

    /// The context AppKit is drawing in, or nil when AppKit is not loaded or nothing is being drawn.
    static var appKitContext: CGContext? {
        let current = NSSelectorFromString("currentContext"), cg = NSSelectorFromString("CGContext")
        guard let type = NSClassFromString("NSGraphicsContext") as? NSObject.Type, type.responds(to: current),
              let context = type.perform(current)?.takeUnretainedValue() as? NSObject, context.responds(to: cg) else { return nil }
        typealias Read = @convention(c) (AnyObject, Selector) -> Unmanaged<CGContext>?
        return unsafeBitCast(context.method(for: cg), to: Read.self)(context, cg)?.takeUnretainedValue()
    }

    /// The classes, loaded in the process, that an archive may name for the values of a key.
    static func classes(named names: [String]) -> [AnyClass] { names.compactMap { NSClassFromString($0) } }

    /// An image of the process's kind made of the data of an image file, or nil when it is not one.
    static func image(data: Data) -> AnyObject? {
        let names = isUIKit ? ["UIImage", "NSImage"] : ["NSImage", "UIImage"], initializer = NSSelectorFromString("initWithData:")
        guard let type = names.lazy.compactMap({ NSClassFromString($0) }).first, let implementation = class_getMethodImplementation(type, initializer),
              let made = (type as AnyObject).perform(NSSelectorFromString("alloc")) else { return nil }
        typealias Make = @convention(c) (AnyObject, Selector, NSData) -> Unmanaged<AnyObject>?
        // alloc hands over one reference, which the initializer takes and gives back.
        return unsafeBitCast(implementation, to: Make.self)(made.takeUnretainedValue(), initializer, data as NSData)?.takeRetainedValue()
    }

    /// The size of an image of either kind, in points.
    static func size(of image: AnyObject?) -> CGSize? {
        guard let image = image as? NSObject, image.responds(to: NSSelectorFromString("size")) else { return nil }
        return image.value(forKey: "size") as? CGSize
    }
}
