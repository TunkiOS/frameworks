import CarbonCorePrivate

/// Turns a key into text with a keyboard layout's tables, and moves a dead key state on.
// QUIRK: letting a key go gives the text that pressing it gives, a dead key's own mark included, and a repeat of a key completes the dead key that
// the press completed. Observed on macOS 27.0, pinned by TestKeyTranslation in Tests/main.m.
@_cdecl("UCKeyTranslate")
public func UCKeyTranslate(_ keyLayoutPtr: UnsafeRawPointer?, _ virtualKeyCode: UInt16, _ keyAction: UInt16, _ modifierKeyState: UInt32, _ keyboardType: UInt32, _ keyTranslateOptions: UInt32,
                           _ deadKeyState: UnsafeMutablePointer<UInt32>?, _ maxStringLength: UInt, _ actualStringLength: UnsafeMutablePointer<UInt>?, _ unicodeString: UnsafeMutablePointer<UInt16>?) -> Int32 {
    guard let keyLayoutPtr, let deadKeyState, let actualStringLength, let unicodeString else { return -50 }
    var state = deadKeyState.pointee
    guard let text = try? KeyLayout(keyLayoutPtr).translate(key: virtualKeyCode, action: keyAction, modifiers: modifierKeyState, keyboard: keyboardType,
                                                            ignoresDeadKeys: keyTranslateOptions & 1 != 0, state: &state) else { return -50 }
    guard text.count <= Int(clamping: maxStringLength) else {
        actualStringLength.pointee = 0
        return -25340
    }
    deadKeyState.pointee = state
    actualStringLength.pointee = UInt(text.count)
    for (index, unit) in text.enumerated() { unicodeString[index] = unit }
    return 0
}
