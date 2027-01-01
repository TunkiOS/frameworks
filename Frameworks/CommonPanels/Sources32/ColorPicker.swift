// ColorPicker.h's and FontPanel.h's dialogs in the 32-bit CommonPanels on
// Linux, where there is no color picker and no Fonts panel to show: asking
// for a color ends as if the user cancelled, and the panel is never visible.
#if !canImport(Darwin) && !_pointerBitWidth(_64)

/// userCanceledErr.
private let userCanceled: Int16 = -128
/// fontPanelShowErr: the Fonts panel can't be shown.
private let fontPanelCannotShow: Int32 = -8880
/// fontPanelSelectionStyleErr.
private let fontPanelBadStyle: Int32 = -8881

/// ColorPickerInfo and NColorPickerInfo, packed to 2 bytes, both 312 bytes
/// with their newColorChosen at 310: the color (12), the destination profile
/// (4), the flags (4), the placement (2), the origin (4), the picker's type
/// (4), two procedures and their data (12), the prompt (256) and the menu
/// items (12) come before it.
private let newColorChosenOffset = 310

/// Says that no color was chosen.
private func cancel(_ info: UnsafeMutableRawPointer?) -> Int16 {
    info?.storeBytes(of: 0, toByteOffset: newColorChosenOffset, as: UInt8.self)
    return userCanceled
}

/// PickColor: userCanceledErr, with newColorChosen false and the color as it was.
@c(PickColor)
public func pickColor(_ theColorInfo: UnsafeMutableRawPointer?) -> Int16 { cancel(theColorInfo) }

/// NPickColor: userCanceledErr, with newColorChosen false and the color as it was.
@c(NPickColor)
public func nPickColor(_ theColorInfo: UnsafeMutableRawPointer?) -> Int16 { cancel(theColorInfo) }

// MARK: The Fonts panel

/// FPIsFontPanelVisible: false.
@c(FPIsFontPanelVisible)
public func fpIsFontPanelVisible() -> UInt8 { 0 }

/// FPShowHideFontPanel: fontPanelShowErr.
@c(FPShowHideFontPanel)
public func fpShowHideFontPanel() -> Int32 { fontPanelCannotShow }

/// SetFontInfoForSelection: nothing to show the styles in, so they are only
/// checked: fontPanelSelectionStyleErr for a style type that is neither
/// ATSUI's ('astl') nor QuickDraw's ('qstl').
@c(SetFontInfoForSelection)
public func setFontInfoForSelection(_ iStyleType: UInt32, _ iNumStyles: UInt32, _ iStyles: UnsafeMutableRawPointer?,
                                    _ iFPEventTarget: UnsafeMutableRawPointer?) -> Int32 {
    iStyleType == 0x6173_746C || iStyleType == 0x7173_746C ? 0 : fontPanelBadStyle
}

// MARK: Universal procedure pointers, each of which is its procedure

/// A color picker's color-changed procedure: the program's data and the new color.
private typealias ColorChanged = @convention(c) (Int, UnsafeMutableRawPointer?) -> Void
/// A color picker's event procedure: an event, and whether it was handled.
private typealias UserEvent = @convention(c) (UnsafeMutableRawPointer?) -> UInt8

/// NewColorChangedUPP: the procedure itself.
@c(NewColorChangedUPP)
public func newColorChangedUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewNColorChangedUPP: the procedure itself.
@c(NewNColorChangedUPP)
public func newNColorChangedUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// NewUserEventUPP: the procedure itself.
@c(NewUserEventUPP)
public func newUserEventUPP(_ userRoutine: UnsafeMutableRawPointer?) -> UnsafeMutableRawPointer? { userRoutine }

/// DisposeColorChangedUPP: nothing to free.
@c(DisposeColorChangedUPP)
public func disposeColorChangedUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeNColorChangedUPP: nothing to free.
@c(DisposeNColorChangedUPP)
public func disposeNColorChangedUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// DisposeUserEventUPP: nothing to free.
@c(DisposeUserEventUPP)
public func disposeUserEventUPP(_ userUPP: UnsafeMutableRawPointer?) {}

/// InvokeColorChangedUPP: calls the procedure.
@c(InvokeColorChangedUPP)
public func invokeColorChangedUPP(_ userData: Int, _ newColor: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: ColorChanged.self)(userData, newColor) }
}

/// InvokeNColorChangedUPP: calls the procedure.
@c(InvokeNColorChangedUPP)
public func invokeNColorChangedUPP(_ userData: Int, _ newColor: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) {
    userUPP.map { unsafeBitCast($0, to: ColorChanged.self)(userData, newColor) }
}

/// InvokeUserEventUPP: calls the procedure and gives its answer; false with none.
@c(InvokeUserEventUPP)
public func invokeUserEventUPP(_ event: UnsafeMutableRawPointer?, _ userUPP: UnsafeMutableRawPointer?) -> UInt8 {
    userUPP.map { unsafeBitCast($0, to: UserEvent.self)(event) } ?? 0
}
#endif
