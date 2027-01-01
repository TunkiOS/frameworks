import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

@objc @implementation
extension UIScreen {
    @nonobjc private let record = ScreenRecord()

    /// The one screen; made the first time it is asked for, on whichever
    /// thread asks first, since renderers read its scale on any thread.
    @objc(mainScreen) class var main: UIScreen {
        ScreenHolder.lock.withLock {
            if let made = ScreenHolder.main { return made }
            let made = UIScreen()
            ScreenHolder.main = made
            return made
        }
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
    /// The screen's rectangle and mode; the words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        "<\(NSStringFromClass(type(of: self))): 0x\(String(addressNumber(self), radix: 16)); bounds: \(__NSStringFromCGRect(bounds)); mode: \(currentMode?.description ?? "(null)")>"
    }

    /// Pixels in a point.
    @objc var scale: CGFloat { record.scale }
    /// The same as the scale: content is drawn at the display's own.
    @objc var nativeScale: CGFloat { record.scale }
    /// Sixty frames a second until something knows better.
    @objc var maximumFramesPerSecond: Int { 60 }

    /// The traits of the screen: its scale, the device's idiom, size classes
    /// from its size (compact below 600 points across, regular from there; the
    /// same for the height), and the system's standard values for the rest.
    @objc var traitCollection: UITraitCollection {
        let size = record.size
        var values = TraitValues()
        values[TraitID.idiom] = .integer(UIDevice.current.userInterfaceIdiom.rawValue)
        values[TraitID.scale] = .float(Double(record.scale))
        values[TraitID.gamut] = .integer(UIDisplayGamut.SRGB.rawValue)
        values[TraitID.horizontal] = .integer((size.width >= 600 ? UIUserInterfaceSizeClass.regular : .compact).rawValue)
        values[TraitID.vertical] = .integer((size.height >= 600 ? UIUserInterfaceSizeClass.regular : .compact).rawValue)
        values[TraitID.style] = .integer(UIUserInterfaceStyle.light.rawValue)
        values[TraitID.direction] = .integer(UITraitEnvironmentLayoutDirection.leftToRight.rawValue)
        values[TraitID.forceTouch] = .integer(UIForceTouchCapability.unavailable.rawValue)
        values[TraitID.contentSize] = .object(ContentSizeCategories.large)
        values[TraitID.contrast] = .integer(UIAccessibilityContrast.normal.rawValue)
        values[TraitID.level] = .integer(UIUserInterfaceLevel.base.rawValue)
        values[TraitID.dynamicRange] = .integer(UIImage.DynamicRange.standard.rawValue)
        return UITraitCollection(values: values)
    }

    @objc(traitCollectionDidChange:) func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {}

    @objc var brightness: CGFloat {
        get { record.brightness }
        set { record.brightness = min(max(newValue, 0), 1) }
    }

    @objc var wantsSoftwareDimming: Bool {
        get { record.wantsSoftwareDimming }
        set { record.wantsSoftwareDimming = newValue }
    }

    @objc var overscanCompensation: UIScreen.OverscanCompensation {
        get { record.overscanCompensation }
        set { record.overscanCompensation = newValue }
    }

    @objc var overscanCompensationInsets: UIEdgeInsets { UIEdgeInsets() }
    @objc(mirroredScreen) var mirrored: UIScreen? { nil }
    @objc(captured) var isCaptured: Bool {
        @objc(isCaptured) get { false }
    }
    @objc var calibratedLatency: CFTimeInterval { 0 }
    @objc var referenceDisplayModeStatus: UIScreen.ReferenceDisplayModeStatus { .notSupported }
    @objc var currentEDRHeadroom: CGFloat { 1 }
    @objc var potentialEDRHeadroom: CGFloat { 1 }
    /// None: nothing takes focus on this screen.
    @objc weak var focusedView: UIView? { nil }
    @objc var supportsFocus: Bool { false }

    /// The bounds below the status bar, while the application shows one.
    @objc var applicationFrame: CGRect {
        let bar = UIApplication.shared.statusBarFrame
        var frame = bounds
        frame.origin.y = bar.maxY
        frame.size.height -= bar.height
        return frame
    }

    @objc(displayLinkWithTarget:selector:) func displayLink(target: Any, selector sel: Selector) -> CADisplayLink? {
        CADisplayLink.displayLink(target: target, selector: sel)
    }

    /// A view as large as the screen; the screen's pixels are not read.
    @objc(snapshotViewAfterScreenUpdates:) func snapshotView(afterScreenUpdates afterUpdates: Bool) -> UIView {
        UIView(frame: bounds)
    }

    /// Gives the screen a new size in points and a scale; sizes and scales that are not positive are ignored.
    @objc(_compatConfigureWithBounds:scale:)
    func _compatConfigure(withBounds bounds: CGRect, scale: CGFloat) {
        guard bounds.width > 0, bounds.height > 0, scale > 0 else { return }
        record.size = bounds.size
        record.scale = scale
    }
}

/// A screen's values, in an object of their own, until a platform layer configures them.
final class ScreenRecord {
    #if targetEnvironment(macCatalyst)
    // QUIRK: with no window scene, the main screen of Mac Catalyst is 960 by
    // 600 points at two pixels a point, whatever the display; observed by
    // reading UIScreen.main on Mac Catalyst 27.0 (macOS 27.0), pinned by the
    // screen checks in Tests/SceneTests.swift.
    var size = CGSize(width: 960, height: 600)
    var scale: CGFloat = 2
    #else
    /// A phone-sized screen at three pixels a point.
    var size = CGSize(width: 390, height: 844)
    var scale: CGFloat = 3
    #endif
    var brightness: CGFloat = 1
    var wantsSoftwareDimming = false
    var overscanCompensation = UIScreen.OverscanCompensation.scale
}

/// The main screen, made once under the lock.
private enum ScreenHolder {
    static let lock = NSLock()
    nonisolated(unsafe) static var main: UIScreen?
}
