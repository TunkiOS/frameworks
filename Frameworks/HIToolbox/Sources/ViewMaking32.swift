// Making the views of the 32-bit HIToolbox that start in no window, as those
// with an HI…Create call do, off Apple platforms.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteEvents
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

enum Views {
    /// Registers kHIViewClassID, which a program makes its own views from. An
    /// object of a class over it is a hidden view in no window, whose handlers
    /// draw it. Done before a program can name the class.
    static let setUp: Void = {
        _ = Controls.setUp
        addToolboxObjectLeaving(tellViewDisposed)
        let handler = HIObjectClassHandler(types: [HIObjectEvent.construct, HIObjectEvent.destruct], constructData: 0, construct: { event in
            guard let made = Toolbars.address(in: event.event, HIObjectEvent.instanceParameter) else { return -50 }
            // One CreateCustomControl makes starts in its window.
            let making = ControlInTheMaking.current
            let control = GraphiteControls.Control(bounds: making?.bounds ?? .zero, definition: StandardControlDefinition())
            let model = ControlModel(address: made, window: making?.window ?? 0, control: control)
            makeCustomView(model)
            if making != nil {
                ControlRegistry.shared.add(model)
                return 0
            }
            model.control.hide()
            ControlRegistry.shared.addOutsideWindows(model)
            return 0
        }, constructed: initializeView, install: { target, _ in
            guard let made = target.object?.address else { return }
            // There is nothing to initialize, but a class over this one asks
            // whether it went well.
            _ = target.install(key: EventHandlerKey(procedure: UInt.max, userData: made), types: [HIObjectEvent.initialize]) { _, _ in .handled }
        })
        _ = HIObjectClassRegistry.shared.register("com.apple.hiview", base: nil, options: 0, handler: handler)
    }()
}
#endif
