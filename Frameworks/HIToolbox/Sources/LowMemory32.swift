// The low-memory setters of the 32-bit HIToolbox, off Apple platforms. The
// getters, which every platform has, are in EventQueries.swift.
#if !canImport(Darwin) && !_pointerBitWidth(_64)
import HIToolboxPrivate

@c(LMSetKbdType)
public func setKeyboardType(_ value: UInt8) { KeyboardInput.settings.keyboardType = value }

@c(LMSetKbdLast)
public func setLastKeyboardType(_ value: UInt8) { KeyboardInput.settings.lastKeyboardType = value }

@c(LMSetKeyThresh)
public func setKeyThreshold(_ value: Int16) { KeyboardInput.settings.keyThreshold = value }

@c(LMSetKeyRepThresh)
public func setKeyRepeatThreshold(_ value: Int16) { KeyboardInput.settings.keyRepeatThreshold = value }

/// LMGetWordRedraw and LMSetWordRedraw: TextEdit's redrawing setting, kept
/// for the program. TextEdit here draws whole lines and doesn't read it.
@c(LMGetWordRedraw)
public func wordRedraw() -> UInt8 { KeyboardInput.settings.wordRedraw }

@c(LMSetWordRedraw)
public func setWordRedraw(_ value: UInt8) { KeyboardInput.settings.wordRedraw = value }
#endif
