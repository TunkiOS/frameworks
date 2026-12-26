// Control font styles in the 32-bit HIToolbox, off Apple platforms. A
// style is kept in the control and drawn with by GraphiteControls. The text
// the List Manager draws for a list box is in its window's QuickDraw port,
// which is given the style's font for that long.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import GraphiteCore
import Graphite2D
import GraphiteControls
import HIToolboxPrivate
import HIToolboxHeaders

private let noError: Int16 = 0
private let parameterError: Int16 = -50

/// The style a ControlFontStyleRec a program passed holds; nil for NULL.
func controlFontStyle(_ record: UnsafeRawPointer?) -> ControlFontStyle? {
    record.flatMap { ControlFontStyle(record: Array(UnsafeRawBufferPointer(start: $0, count: ControlFontStyle.recordSize))) }
}

/// SetControlFontStyle: draws a control's text in a style, or in the
/// system or window font again when no flag is set. A NULL style is
/// paramErr, which is our choice.
@c(SetControlFontStyle)
public func setControlFontStyle(_ control: OpaquePointer?, _ style: UnsafeRawPointer?) -> Int16 {
    guard let found = controlModel(control) else { return Int16(ControlStatus.unknownControl) }
    guard let style = controlFontStyle(style) else { return parameterError }
    found.control.fontStyle = style
    redrawControlText(found)
    return noError
}

/// Gives a window's own port the text settings of its QuickDraw port, for
/// a control that draws in the window's font.
func takeWindowFont(for control: ControlModel) {
    guard control.control.usesOwnersFont, let owner = windowModel(OpaquePointer(bitPattern: control.window)),
          let port = windowPort(owner) else { return }
    owner.window.port.text = TextSettings(font: GetPortTextFont(port), face: UInt8(truncatingIfNeeded: GetPortTextFace(port)),
                                          size: GetPortTextSize(port), mode: TransferMode(rawValue: GetPortTextMode(port)))
}

/// Runs work that draws a list box's cells, with its window's QuickDraw
/// port in the box's font style, if it has one.
func withListFont<Result>(_ box: ControlModel, _ work: () -> Result) -> Result {
    guard !box.control.fontStyle.flags.isEmpty, let owner = windowModel(OpaquePointer(bitPattern: box.window)),
          let port = windowPort(owner) else { return work() }
    let window = OpaquePointer(bitPattern: box.window)
    let settings = box.control.fontStyle.textSettings
    let saved = (GetPortTextFont(port), GetPortTextFace(port), GetPortTextSize(port), GetPortTextMode(port))
    func use(_ values: (Int16, StyleParameter, Int16, Int16)) {
        var current: GrafPtr?
        GetPort(&current)
        SetPort(port)
        TextFont(values.0)
        TextFace(values.1)
        TextSize(values.2)
        TextMode(values.3)
        if let current { SetPort(current) }
    }
    use((settings.font, StyleParameter(settings.face), settings.size, settings.mode.rawValue))
    // The work may call the program, which may close the window.
    defer { if windowModel(window) === owner { use(saved) } }
    return work()
}
#endif
