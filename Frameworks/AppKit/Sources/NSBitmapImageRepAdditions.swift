#if os(macOS)
import CoreGraphics
import Foundation

@objc(NSBitmapImageRepAdditions) @implementation
extension NSBitmapImageRep {
    /// Copies the pixels under the rectangle, in the current context's
    /// coordinates, from the current context when it draws into a bitmap.
    @objc(initWithFocusedViewRect:) convenience init?(focusedViewRect rect: NSRect) {
        guard rect.width > 0, rect.height > 0, let context = NSGraphicsContext.current?.cgContext,
              let whole = context.makeImage() else { return nil }
        // The transform takes the rectangle to the bitmap's pixels, whose
        // rows count up from the bottom; its image runs from the top row down.
        let device = rect.applying(context.ctm).integral
        let crop = CGRect(x: device.minX, y: CGFloat(whole.height) - device.maxY, width: device.width, height: device.height)
        guard let part = whole.cropping(to: crop) else { return nil }
        self.init(cgImage: part)
        // Pixels copied from a device RGB bitmap stay device RGB.
        if part.colorSpace == CGColorSpaceCreateDeviceRGB() { colorSpaceName = .deviceRGB }
        size = rect.size
    }

    /// The pixels' color space: the one Core Graphics reads them in, else the one their space name names.
    @objc var colorSpace: NSColorSpace {
        if let space = cgLayout(forContext: false)?.space, let made = NSColorSpace(cgColorSpace: space) { return made }
        switch colorSpaceName.rawValue {
        case "NSDeviceRGBColorSpace": return .deviceRGB
        case "NSDeviceWhiteColorSpace": return .deviceGray
        case "NSCalibratedWhiteColorSpace": return .genericGray
        case "NSDeviceCMYKColorSpace": return .deviceCMYK
        default: return .genericRGB
        }
    }
}
#endif
