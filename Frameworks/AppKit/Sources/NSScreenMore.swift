#if os(macOS)
import Foundation
import AppKitPrivate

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
}
#endif
