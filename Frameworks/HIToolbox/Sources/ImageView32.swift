// HIImageView's calls of the 32-bit HIToolbox, off Apple platforms. The view
// keeps its image and says how it is to be shown, but doesn't draw it:
// nothing here draws a CGImageRef, or knows its size to scroll it.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import Foundation
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int32 = 0
private let parameterError: Int32 = -50
private let memoryFullError: Int32 = -108

/// The image views, whose images are released when they go.
private enum ImageViews {
    nonisolated(unsafe) static var models: [UInt: ControlModel] = [:]
    static let setUp: Void = addToolboxObjectFinalizer { address in
        guard let gone = models.removeValue(forKey: address) else { return }
        release(gone.image)
        gone.image = 0
    }
}

private func find(_ view: OpaquePointer?) -> ControlModel? {
    controlModel(view).flatMap { $0.custom == nil && $0.control.kind == .imageView ? $0 : nil }
}

/// A call about an image view: the HIView calls' result for no view, and
/// paramErr for another kind of view.
private func with(_ view: OpaquePointer?, _ body: (ControlModel) -> Void) -> Int32 {
    guard controlModel(view) != nil else { return ViewStatus.noView }
    guard let found = find(view) else { return parameterError }
    body(found)
    return noError
}

/// Keeps an image, an address, for a view in place of the one it had.
func setImage(_ image: UInt, of found: ControlModel) {
    let old = found.image
    found.image = image
    // The new one first: it may be the old one.
    retain(image)
    release(old)
}

@c(HIImageViewCreate)
public func createImageView(_ image: OpaquePointer?, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let output else { return parameterError }
    _ = ImageViews.setUp
    guard let made = makeHiddenView(.imageView, frame: nil) else { return memoryFullError }
    ImageViews.models[made.address] = made
    setImage(UInt(bitPattern: image), of: made)
    output.pointee = OpaquePointer(bitPattern: made.address)
    return noError
}

@c(HIImageViewSetImage)
public func setImageViewImage(_ view: OpaquePointer?, _ image: OpaquePointer?) -> Int32 {
    with(view) { setImage(UInt(bitPattern: image), of: $0) }
}

@c(HIImageViewCopyImage)
public func copyImageViewImage(_ view: OpaquePointer?) -> OpaquePointer? {
    guard let image = find(view)?.image else { return nil }
    retain(image)
    return OpaquePointer(bitPattern: image)
}

@c(HIImageViewSetOpaque)
public func setImageViewOpaque(_ view: OpaquePointer?, _ isOpaque: UInt8) -> Int32 {
    with(view) { $0.control.imageView.isOpaque = isOpaque != 0 }
}

@c(HIImageViewIsOpaque)
public func isImageViewOpaque(_ view: OpaquePointer?) -> UInt8 { find(view)?.control.imageView.isOpaque == true ? 1 : 0 }

@c(HIImageViewSetAlpha)
public func setImageViewAlpha(_ view: OpaquePointer?, _ alpha: ThemeFloat) -> Int32 {
    with(view) { $0.control.imageView.alpha = Double(alpha) }
}

@c(HIImageViewGetAlpha)
public func imageViewAlpha(_ view: OpaquePointer?) -> ThemeFloat { ThemeFloat(find(view)?.control.imageView.alpha ?? 0) }

@c(HIImageViewSetScaleToFit)
public func setImageViewScaling(_ view: OpaquePointer?, _ scales: UInt8) -> Int32 {
    with(view) { $0.control.imageView.scalesToFit = scales != 0 }
}

@c(HIImageViewGetScaleToFit)
public func imageViewScaling(_ view: OpaquePointer?) -> UInt8 { find(view)?.control.imageView.scalesToFit == true ? 1 : 0 }

@c(HIImageViewSetAutoTransform)
public func setImageViewTransforms(_ view: OpaquePointer?, _ options: UInt32) -> Int32 {
    with(view) { $0.control.imageView.transforms = .init(rawValue: options) }
}

@c(HIImageViewGetAutoTransform)
public func imageViewTransforms(_ view: OpaquePointer?) -> UInt32 { find(view)?.control.imageView.transforms.rawValue ?? 0 }
#endif
