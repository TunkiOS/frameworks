import Foundation
import CoreGraphics

// A screen's modes (one, its native pixel size, as no display can be
// switched here) and its coordinate spaces.

@objc @implementation
extension UIScreenMode {
    @nonobjc final var pixels = CGSize.zero
    @nonobjc final var aspect: CGFloat = 1

    @objc override init() { super.init() }

    @nonobjc convenience init(size: CGSize, pixelAspectRatio: CGFloat) {
        self.init()
        pixels = size
        aspect = pixelAspectRatio
    }

    @objc var size: CGSize { pixels }
    @objc var pixelAspectRatio: CGFloat { aspect }

    /// The class, the address and the size in pixels.
    @objc public override var description: String {
        "<UIScreenMode: \(Unmanaged.passUnretained(self).toOpaque()); size = \(String(format: "%f x %f", pixels.width, pixels.height))>"
    }
}

/// The mode of each screen, kept while the screen's size stays the same.
@MainActor
private var screenModes: [ObjectIdentifier: UIScreenMode] = [:]

@objc(UIScreenModes) @implementation
extension UIScreen {
    /// The screen's one mode.
    @objc var availableModes: [UIScreenMode] { [nativeMode] }

    @objc var preferredMode: UIScreenMode? { nativeMode }

    @objc var currentMode: UIScreenMode? {
        get { nativeMode }
        set {}
    }

    /// The mode of the native bounds, made again when they change.
    @nonobjc private final var nativeMode: UIScreenMode {
        let size = nativeBounds.size
        if let mode = screenModes[ObjectIdentifier(self)], mode.size == size { return mode }
        let mode = UIScreenMode(size: size, pixelAspectRatio: 1)
        screenModes[ObjectIdentifier(self)] = mode
        return mode
    }

    @objc var coordinateSpace: any UICoordinateSpace { self }

    @objc var fixedCoordinateSpace: any UICoordinateSpace { FixedScreenSpace(screen: self) }

    // QUIRK: asking a screen for its focused item raises
    // NSInternalInconsistencyException; observed by calling it on Mac
    // Catalyst 27, pinned by testScreenModes in Tests/AppValueTests.swift.
    @objc weak var focusedItem: (any UIFocusItem)? {
        NSException(name: .internalInconsistencyException, reason: "Accessing the focus system through UIScreen is no longer supported.", userInfo: nil).raise()
        return nil
    }
}

@objc(UICoordinateSpace) @implementation
extension UIScreen {
    @objc(convertPoint:toCoordinateSpace:) func convert(_ point: CGPoint, to coordinateSpace: any UICoordinateSpace) -> CGPoint {
        ScreenSpaces.convert(point, toward: coordinateSpace)
    }

    @objc(convertPoint:fromCoordinateSpace:) func convert(_ point: CGPoint, from coordinateSpace: any UICoordinateSpace) -> CGPoint {
        ScreenSpaces.convert(point, from: coordinateSpace)
    }

    @objc(convertRect:toCoordinateSpace:) func convert(_ rect: CGRect, to coordinateSpace: any UICoordinateSpace) -> CGRect {
        CGRect(origin: ScreenSpaces.convert(rect.origin, toward: coordinateSpace), size: rect.size)
    }

    @objc(convertRect:fromCoordinateSpace:) func convert(_ rect: CGRect, from coordinateSpace: any UICoordinateSpace) -> CGRect {
        CGRect(origin: ScreenSpaces.convert(rect.origin, from: coordinateSpace), size: rect.size)
    }
}

/// Conversions between the screen's points and other spaces. Nothing turns
/// the interface here, so the screen's two spaces are the same, and a
/// window's frame is where it sits on the screen.
@MainActor
enum ScreenSpaces {
    static func convert(_ point: CGPoint, toward space: any UICoordinateSpace) -> CGPoint {
        if space is UIScreen || space is FixedScreenSpace { return point }
        if let view = space as? UIView {
            let origin = rootWindow(of: view)?.frame.origin ?? .zero
            return view.convert(CGPoint(x: point.x - origin.x, y: point.y - origin.y), from: nil as UIView?)
        }
        return space.convert(point, from: UIScreen.main)
    }

    static func convert(_ point: CGPoint, from space: any UICoordinateSpace) -> CGPoint {
        if space is UIScreen || space is FixedScreenSpace { return point }
        if let view = space as? UIView {
            let inWindow = view.convert(point, to: nil as UIView?)
            let origin = rootWindow(of: view)?.frame.origin ?? .zero
            return CGPoint(x: inWindow.x + origin.x, y: inWindow.y + origin.y)
        }
        return space.convert(point, to: UIScreen.main)
    }

    private static func rootWindow(of view: UIView) -> UIWindow? {
        var top: UIView = view
        while let up = top.superview { top = up }
        return top as? UIWindow
    }
}

/// The screen's coordinates with the device held upright.
final class FixedScreenSpace: NSObject, UICoordinateSpace {
    private weak var screen: UIScreen?

    init(screen: UIScreen) {
        self.screen = screen
        super.init()
    }

    var bounds: CGRect { screen?.bounds ?? .zero }

    func convert(_ point: CGPoint, to coordinateSpace: any UICoordinateSpace) -> CGPoint { ScreenSpaces.convert(point, toward: coordinateSpace) }
    func convert(_ point: CGPoint, from coordinateSpace: any UICoordinateSpace) -> CGPoint { ScreenSpaces.convert(point, from: coordinateSpace) }
    func convert(_ rect: CGRect, to coordinateSpace: any UICoordinateSpace) -> CGRect {
        CGRect(origin: ScreenSpaces.convert(rect.origin, toward: coordinateSpace), size: rect.size)
    }
    func convert(_ rect: CGRect, from coordinateSpace: any UICoordinateSpace) -> CGRect {
        CGRect(origin: ScreenSpaces.convert(rect.origin, from: coordinateSpace), size: rect.size)
    }
}
