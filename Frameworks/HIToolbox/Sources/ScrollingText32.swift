// The scrolling text box's text in the 32-bit HIToolbox, off Apple
// platforms: read from the program's resources, and scrolled as idle time
// comes. HIToolboxPrivate's ScrollingTextControls has its settings.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import GraphiteControls
import GraphiteWindows
import HIToolboxPrivate
import HIToolboxHeaders

/// Shows a 'TEXT' resource's text in a scrolling text box, from its top;
/// none for a resource no open file has. A 'styl' resource isn't read.
func loadScrollingText(_ id: Int16, into model: ControlModel) {
    var text: [UInt8] = []
    if let handle = HIToolboxHeaders.GetResource(0x5445_5854, id), let block = handle.pointee {
        let size = max(Int(HIToolboxHeaders.GetHandleSize(handle)), 0)
        text = Array(UnsafeRawBufferPointer(start: UnsafeRawPointer(block), count: size))
    }
    model.control.text = text
    model.control.rewindText()
    // So that it can scroll before it is drawn.
    if let owner = windowModel(OpaquePointer(bitPattern: model.window)) { model.control.measureScrollingText(in: owner.window.port) }
}

/// Gives a box that scrolls itself the time, and draws it if it scrolled.
func idleScrollingText(_ model: ControlModel) {
    let ticks = UInt32(truncatingIfNeeded: Int64(currentEventTime() * 60))
    if model.control.scrollText(now: ticks) { redrawControl(model) }
}

/// CreateScrollingTextBoxControl: the delays and the amount are kept only
/// for a box that scrolls itself.
@c(CreateScrollingTextBoxControl)
public func createScrollingTextBoxControl(_ window: OpaquePointer?, _ bounds: UnsafePointer<HIToolboxHeaders.Rect>?,
                                          _ contents: Int16, _ autoScroll: UInt8, _ delayBefore: UInt32, _ delayBetween: UInt32,
                                          _ amount: UInt16, _ output: UnsafeMutablePointer<OpaquePointer?>?) -> Int32 {
    guard let bounds = bounds?.pointee, let output else { return -50 } // paramErr
    guard windowModel(window) != nil else { return WindowStatus.invalidWindow }
    let place = GraphiteCore.Rect(top: bounds.top, left: bounds.left, bottom: bounds.bottom, right: bounds.right)
    guard let made = Controls.make(in: window, bounds: place, kind: .scrollingText(autoScrolls: autoScroll != 0), title: PascalString())
    else { return -108 } // memFullErr
    if autoScroll != 0 {
        made.control.delayBeforeScrolling = delayBefore
        made.control.delayBetweenScrolls = delayBetween
        made.control.scrollAmount = amount
    }
    loadScrollingText(contents, into: made)
    output.pointee = OpaquePointer(bitPattern: made.address)
    return 0
}
#endif
