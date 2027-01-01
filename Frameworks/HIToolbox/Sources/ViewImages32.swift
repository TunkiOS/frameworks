// The HIView calls of the 32-bit HIToolbox, off Apple platforms, that make a
// Core Graphics image of a view and set a context up for a view's text.
// Sources/Images32.c has the Core Graphics calls themselves.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteControls
import GraphiteViews
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

@_silgen_name("HIToolboxCreateImageOfPort")
private func makeImage(of port: CGrafPtr, _ part: UnsafePointer<HIToolboxHeaders.Rect>) -> GraphicsReference?
@_silgen_name("HIToolboxSetTextFill")
private func setTextFill(_ context: GraphicsReference, _ isDimmed: UInt8)

private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Int32) -> Int32 {
    guard let found = controlModel(view) else { return ViewStatus.noView }
    placeViews(ofWindow: found.window)
    return body(found)
}

/// HIViewCreateOffscreenImage: an image of a view and the views in it, as
/// they are drawn in their window, and the view's place in the image. Nothing
/// is drawn outside a view's bounds here, so the image is of the view's size
/// and the view at its top left. A view in no window can't be drawn, and has
/// no image.
@c(HIViewCreateOffscreenImage)
public func createOffscreenImage(ofView view: OpaquePointer?, _ options: UInt32, _ frame: UnsafeMutablePointer<HIRect>?,
                                 _ output: UnsafeMutablePointer<GraphicsReference?>?) -> Int32 {
    with(view) { found in
        guard let output, options == 0 else { return parameterError }
        output.pointee = nil
        let bounds = found.control.bounds
        guard !bounds.isEmpty, let owner = windowModel(OpaquePointer(bitPattern: found.window)), let port = windowPort(owner) else {
            return parameterError
        }
        redrawControl(found)
        var part = HIToolboxHeaders.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
        guard let image = makeImage(of: port, &part) else { return memoryFullError }
        output.pointee = image
        frame?.pointee = HIRect(origin: HIPoint(x: 0, y: 0),
                                size: HISize(width: ThemeFloat(bounds.width), height: ThemeFloat(bounds.height)))
        return noError
    }
}

/// HIViewSetUpTextColor: a context fills with the color of the view's text,
/// black, or gray while the view is inactive or disabled.
@c(HIViewSetUpTextColor)
public func setUpTextColor(ofView view: OpaquePointer?, _ context: GraphicsReference?) -> Int32 {
    with(view) { found in
        guard let context else { return parameterError }
        setTextFill(context, found.control.isActiveInHierarchy && found.control.isEnabled ? 0 : 1)
        return noError
    }
}

/// HIViewFlashDirtyArea: a debugging aid that shows for a moment what a
/// window is about to draw again. A flash leaves nothing drawn, and none is
/// shown here.
@c(HIViewFlashDirtyArea)
public func flashDirtyArea(ofWindow window: OpaquePointer?) -> Int32 {
    windowModel(window) == nil ? WindowStatus.invalidWindow : noError
}
#endif
