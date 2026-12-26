// Making the views of the 32-bit HIToolbox that start in no window, as those
// with an HI…Create call do, off Apple platforms.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteViews
import HIToolboxPrivate
import HIToolboxHeaders

/// A hidden view in no window, with its object, which the program puts in one
/// or releases. No frame is an empty one. Nil if there is no room for it.
func makeHiddenView(_ kind: GraphiteControls.ControlKind, frame: UnsafePointer<HIRect>?) -> ControlModel? {
    _ = Controls.setUp
    guard let object = makeToolboxObject(classIdentifier: "com.apple.HIView") else { return nil }
    let model = ControlModel(address: object.address, window: 0, control: GraphiteControls.Control(kind: kind, bounds: .zero))
    model.control.hide()
    ControlRegistry.shared.addOutsideWindows(model)
    if let frame = frame?.pointee {
        ControlRegistry.shared.setFrame(ViewRect(x: Double(frame.origin.x), y: Double(frame.origin.y),
                                                 width: Double(frame.size.width), height: Double(frame.size.height)), of: model)
    }
    return model
}
#endif
