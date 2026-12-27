#if os(macOS)
import Foundation
import AppKitPrivate
import QuartzCore

/// The depths a window on a screen can have, ending with a zero.
nonisolated(unsafe) private let supportedDepths: UnsafeMutablePointer<NSWindow.Depth> = {
    let values: [Int32] = [264, 516, 520, 528, 544, 0]
    let depths = UnsafeMutablePointer<NSWindow.Depth>.allocate(capacity: values.count)
    for (index, value) in values.enumerated() { (depths + index).initialize(to: NSWindow.Depth(rawValue: value)!) }
    return depths
}()

@objc(NSScreenMore) @implementation
extension NSScreen {
    @objc class var screensHaveSeparateSpaces: Bool { false }

    /// QUIRK: 520, 8 bits a sample of RGB, as the main screen reports; observed on macOS 27.0.1, pinned by ScreenTests.
    @objc var depth: NSWindow.Depth { NSWindow.Depth(rawValue: 520)! }

    @objc var deviceDescription: [NSDeviceDescriptionKey: Any] {
        let dpi = 72 * backingScaleFactor
        return [
            NSDeviceDescriptionKey("NSScreenNumber"): NSNumber(value: (NSScreen.screens.firstIndex { $0 === self } ?? 0) + 1),
            NSDeviceDescriptionKey("NSDeviceSize"): NSValue(size: frame.size),
            NSDeviceDescriptionKey("NSDeviceResolution"): NSValue(size: NSSize(width: dpi, height: dpi)),
            NSDeviceDescriptionKey("NSDeviceIsScreen"): "YES",
            NSDeviceDescriptionKey("NSDeviceColorSpaceName"): "NSCalibratedRGBColorSpace",
            NSDeviceDescriptionKey("NSDeviceBitsPerSample"): NSNumber(value: 8),
        ]
    }

    @objc var colorSpace: NSColorSpace? { NSColorSpace.sRGB }

    @objc(backingAlignedRect:options:) func backingAlignedRect(_ rect: NSRect, options: AlignmentOptions) -> NSRect {
        let aligned = BackingAlignment.align(PlainRect(x: Double(rect.minX), y: Double(rect.minY), width: Double(rect.width), height: Double(rect.height)),
                                             options: options.rawValue, scale: Double(backingScaleFactor))
        return NSRect(x: aligned.x, y: aligned.y, width: aligned.width, height: aligned.height)
    }

    @objc var safeAreaInsets: NSEdgeInsets { NSEdgeInsets(top: 0, left: 0, bottom: 0, right: 0) }
    @objc(auxiliaryTopLeftArea) var __auxiliaryTopLeftArea: NSRect { .zero }
    @objc(auxiliaryTopRightArea) var __auxiliaryTopRightArea: NSRect { .zero }
    @objc var maximumExtendedDynamicRangeColorComponentValue: CGFloat { 1 }
    @objc var maximumPotentialExtendedDynamicRangeColorComponentValue: CGFloat { 1 }
    @objc var maximumReferenceExtendedDynamicRangeColorComponentValue: CGFloat { 0 }
    @objc var minimumRefreshInterval: TimeInterval { 1 / Double(max(1, maximumFramesPerSecond)) }
    @objc var maximumRefreshInterval: TimeInterval { 1 / Double(max(1, maximumFramesPerSecond)) }
    @objc var displayUpdateGranularity: TimeInterval { 0 }
    @objc var lastDisplayUpdateTimestamp: TimeInterval { ProcessInfo.processInfo.systemUptime }

    /// QUIRK: 264, 516, 520, 528 and 544, then a zero, as the main screen reports (observed on
    /// macOS 27.0.1); pinned by ApplicationPlaceholderTests.
    @objc var supportedWindowDepths: UnsafePointer<NSWindow.Depth> { UnsafePointer(supportedDepths) }

    @objc(canRepresentDisplayGamut:) func canRepresent(_ displayGamut: NSDisplayGamut) -> Bool {
        if displayGamut.rawValue == 1 { return true } // The sRGB gamut.
        guard let space = colorSpace?.cgColorSpace else { return false }
        return space.isWideGamutRGB
    }

    @objc(CGDirectDisplayID) var __cgDirectDisplayID: CGDirectDisplayID {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
    }

    @objc var touchCapabilities: NSScreen.TouchCapabilities { [] }

    @objc(displayLinkWithTarget:selector:) func displayLink(target: Any, selector: Selector) -> CADisplayLink {
        CADisplayLink.displayLink(target: target, selector: selector)
    }
}
#endif
