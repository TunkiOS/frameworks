import Foundation
import CoreGraphics

@objc @implementation
extension UIScreen {
    @nonobjc private let record = ScreenRecord()

    /// The one screen; made the first time it is asked for.
    @objc(mainScreen) class var main: UIScreen {
        if let made = ScreenHolder.main { return made }
        let made = UIScreen()
        ScreenHolder.main = made
        return made
    }

    /// Every screen: the main one alone.
    @objc class var screens: [UIScreen] { [main] }

    @objc override init() { super.init() }

    /// The screen's rectangle in points.
    @objc var bounds: CGRect { CGRect(origin: .zero, size: record.size) }
    /// The screen's rectangle in pixels: its points times the native scale.
    @objc var nativeBounds: CGRect {
        CGRect(x: 0, y: 0, width: record.size.width * record.scale, height: record.size.height * record.scale)
    }
    /// Pixels in a point.
    @objc var scale: CGFloat { record.scale }
    /// The same as the scale: content is drawn at the display's own.
    @objc var nativeScale: CGFloat { record.scale }
    /// Sixty frames a second until something knows better.
    @objc var maximumFramesPerSecond: Int { 60 }

    /// Gives the screen a new size in points and a scale; sizes and scales that are not positive are ignored.
    @objc(_compatConfigureWithBounds:scale:)
    func _compatConfigure(withBounds bounds: CGRect, scale: CGFloat) {
        guard bounds.width > 0, bounds.height > 0, scale > 0 else { return }
        record.size = bounds.size
        record.scale = scale
    }
}

/// A screen's values, in an object of their own: a phone-sized screen at three pixels a point until configured.
final class ScreenRecord {
    var size = CGSize(width: 390, height: 844)
    var scale: CGFloat = 3
}

@MainActor
private enum ScreenHolder {
    static var main: UIScreen?
}
