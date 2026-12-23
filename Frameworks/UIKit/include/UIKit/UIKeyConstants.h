#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The USB HID usage codes of keyboard and keypad keys, as the USB HID Usage
/// Tables give them for the keyboard page.
API_AVAILABLE(ios(13.4))
typedef NS_ENUM(CFIndex, UIKeyboardHIDUsage) {
    /// Keyboard usage ErrorRollOver.
    UIKeyboardHIDUsageKeyboardErrorRollOver = 0x01,
    /// Keyboard usage POSTFail.
    UIKeyboardHIDUsageKeyboardPOSTFail = 0x02,
    /// Keyboard usage ErrorUndefined.
    UIKeyboardHIDUsageKeyboardErrorUndefined = 0x03,
    /// Keyboard usage A.
    UIKeyboardHIDUsageKeyboardA = 0x04,
    /// Keyboard usage B.
    UIKeyboardHIDUsageKeyboardB = 0x05,
    /// Keyboard usage C.
    UIKeyboardHIDUsageKeyboardC = 0x06,
    /// Keyboard usage D.
    UIKeyboardHIDUsageKeyboardD = 0x07,
    /// Keyboard usage E.
    UIKeyboardHIDUsageKeyboardE = 0x08,
    /// Keyboard usage F.
    UIKeyboardHIDUsageKeyboardF = 0x09,
    /// Keyboard usage G.
    UIKeyboardHIDUsageKeyboardG = 0x0A,
    /// Keyboard usage H.
    UIKeyboardHIDUsageKeyboardH = 0x0B,
    /// Keyboard usage I.
    UIKeyboardHIDUsageKeyboardI = 0x0C,
    /// Keyboard usage J.
    UIKeyboardHIDUsageKeyboardJ = 0x0D,
    /// Keyboard usage K.
    UIKeyboardHIDUsageKeyboardK = 0x0E,
    /// Keyboard usage L.
    UIKeyboardHIDUsageKeyboardL = 0x0F,
    /// Keyboard usage M.
    UIKeyboardHIDUsageKeyboardM = 0x10,
    /// Keyboard usage N.
    UIKeyboardHIDUsageKeyboardN = 0x11,
    /// Keyboard usage O.
    UIKeyboardHIDUsageKeyboardO = 0x12,
    /// Keyboard usage P.
    UIKeyboardHIDUsageKeyboardP = 0x13,
    /// Keyboard usage Q.
    UIKeyboardHIDUsageKeyboardQ = 0x14,
    /// Keyboard usage R.
    UIKeyboardHIDUsageKeyboardR = 0x15,
    /// Keyboard usage S.
    UIKeyboardHIDUsageKeyboardS = 0x16,
    /// Keyboard usage T.
    UIKeyboardHIDUsageKeyboardT = 0x17,
    /// Keyboard usage U.
    UIKeyboardHIDUsageKeyboardU = 0x18,
    /// Keyboard usage V.
    UIKeyboardHIDUsageKeyboardV = 0x19,
    /// Keyboard usage W.
    UIKeyboardHIDUsageKeyboardW = 0x1A,
    /// Keyboard usage X.
    UIKeyboardHIDUsageKeyboardX = 0x1B,
    /// Keyboard usage Y.
    UIKeyboardHIDUsageKeyboardY = 0x1C,
    /// Keyboard usage Z.
    UIKeyboardHIDUsageKeyboardZ = 0x1D,
    /// Keyboard usage 1.
    UIKeyboardHIDUsageKeyboard1 = 0x1E,
    /// Keyboard usage 2.
    UIKeyboardHIDUsageKeyboard2 = 0x1F,
    /// Keyboard usage 3.
    UIKeyboardHIDUsageKeyboard3 = 0x20,
    /// Keyboard usage 4.
    UIKeyboardHIDUsageKeyboard4 = 0x21,
    /// Keyboard usage 5.
    UIKeyboardHIDUsageKeyboard5 = 0x22,
    /// Keyboard usage 6.
    UIKeyboardHIDUsageKeyboard6 = 0x23,
    /// Keyboard usage 7.
    UIKeyboardHIDUsageKeyboard7 = 0x24,
    /// Keyboard usage 8.
    UIKeyboardHIDUsageKeyboard8 = 0x25,
    /// Keyboard usage 9.
    UIKeyboardHIDUsageKeyboard9 = 0x26,
    /// Keyboard usage 0.
    UIKeyboardHIDUsageKeyboard0 = 0x27,
    /// Keyboard usage ReturnOrEnter.
    UIKeyboardHIDUsageKeyboardReturnOrEnter = 0x28,
    /// Keyboard usage Escape.
    UIKeyboardHIDUsageKeyboardEscape = 0x29,
    /// Keyboard usage DeleteOrBackspace.
    UIKeyboardHIDUsageKeyboardDeleteOrBackspace = 0x2A,
    /// Keyboard usage Tab.
    UIKeyboardHIDUsageKeyboardTab = 0x2B,
    /// Keyboard usage Spacebar.
    UIKeyboardHIDUsageKeyboardSpacebar = 0x2C,
    /// Keyboard usage Hyphen.
    UIKeyboardHIDUsageKeyboardHyphen = 0x2D,
    /// Keyboard usage EqualSign.
    UIKeyboardHIDUsageKeyboardEqualSign = 0x2E,
    /// Keyboard usage OpenBracket.
    UIKeyboardHIDUsageKeyboardOpenBracket = 0x2F,
    /// Keyboard usage CloseBracket.
    UIKeyboardHIDUsageKeyboardCloseBracket = 0x30,
    /// Keyboard usage Backslash.
    UIKeyboardHIDUsageKeyboardBackslash = 0x31,
    /// Keyboard usage NonUSPound.
    UIKeyboardHIDUsageKeyboardNonUSPound = 0x32,
    /// Keyboard usage Semicolon.
    UIKeyboardHIDUsageKeyboardSemicolon = 0x33,
    /// Keyboard usage Quote.
    UIKeyboardHIDUsageKeyboardQuote = 0x34,
    /// Keyboard usage GraveAccentAndTilde.
    UIKeyboardHIDUsageKeyboardGraveAccentAndTilde = 0x35,
    /// Keyboard usage Comma.
    UIKeyboardHIDUsageKeyboardComma = 0x36,
    /// Keyboard usage Period.
    UIKeyboardHIDUsageKeyboardPeriod = 0x37,
    /// Keyboard usage Slash.
    UIKeyboardHIDUsageKeyboardSlash = 0x38,
    /// Keyboard usage CapsLock.
    UIKeyboardHIDUsageKeyboardCapsLock = 0x39,
    /// Keyboard usage F1.
    UIKeyboardHIDUsageKeyboardF1 = 0x3A,
    /// Keyboard usage F2.
    UIKeyboardHIDUsageKeyboardF2 = 0x3B,
    /// Keyboard usage F3.
    UIKeyboardHIDUsageKeyboardF3 = 0x3C,
    /// Keyboard usage F4.
    UIKeyboardHIDUsageKeyboardF4 = 0x3D,
    /// Keyboard usage F5.
    UIKeyboardHIDUsageKeyboardF5 = 0x3E,
    /// Keyboard usage F6.
    UIKeyboardHIDUsageKeyboardF6 = 0x3F,
    /// Keyboard usage F7.
    UIKeyboardHIDUsageKeyboardF7 = 0x40,
    /// Keyboard usage F8.
    UIKeyboardHIDUsageKeyboardF8 = 0x41,
    /// Keyboard usage F9.
    UIKeyboardHIDUsageKeyboardF9 = 0x42,
    /// Keyboard usage F10.
    UIKeyboardHIDUsageKeyboardF10 = 0x43,
    /// Keyboard usage F11.
    UIKeyboardHIDUsageKeyboardF11 = 0x44,
    /// Keyboard usage F12.
    UIKeyboardHIDUsageKeyboardF12 = 0x45,
    /// Keyboard usage PrintScreen.
    UIKeyboardHIDUsageKeyboardPrintScreen = 0x46,
    /// Keyboard usage ScrollLock.
    UIKeyboardHIDUsageKeyboardScrollLock = 0x47,
    /// Keyboard usage Pause.
    UIKeyboardHIDUsageKeyboardPause = 0x48,
    /// Keyboard usage Insert.
    UIKeyboardHIDUsageKeyboardInsert = 0x49,
    /// Keyboard usage Home.
    UIKeyboardHIDUsageKeyboardHome = 0x4A,
    /// Keyboard usage PageUp.
    UIKeyboardHIDUsageKeyboardPageUp = 0x4B,
    /// Keyboard usage DeleteForward.
    UIKeyboardHIDUsageKeyboardDeleteForward = 0x4C,
    /// Keyboard usage End.
    UIKeyboardHIDUsageKeyboardEnd = 0x4D,
    /// Keyboard usage PageDown.
    UIKeyboardHIDUsageKeyboardPageDown = 0x4E,
    /// Keyboard usage RightArrow.
    UIKeyboardHIDUsageKeyboardRightArrow = 0x4F,
    /// Keyboard usage LeftArrow.
    UIKeyboardHIDUsageKeyboardLeftArrow = 0x50,
    /// Keyboard usage DownArrow.
    UIKeyboardHIDUsageKeyboardDownArrow = 0x51,
    /// Keyboard usage UpArrow.
    UIKeyboardHIDUsageKeyboardUpArrow = 0x52,
    /// Keypad usage NumLock.
    UIKeyboardHIDUsageKeypadNumLock = 0x53,
    /// Keypad usage Slash.
    UIKeyboardHIDUsageKeypadSlash = 0x54,
    /// Keypad usage Asterisk.
    UIKeyboardHIDUsageKeypadAsterisk = 0x55,
    /// Keypad usage Hyphen.
    UIKeyboardHIDUsageKeypadHyphen = 0x56,
    /// Keypad usage Plus.
    UIKeyboardHIDUsageKeypadPlus = 0x57,
    /// Keypad usage Enter.
    UIKeyboardHIDUsageKeypadEnter = 0x58,
    /// Keypad usage 1.
    UIKeyboardHIDUsageKeypad1 = 0x59,
    /// Keypad usage 2.
    UIKeyboardHIDUsageKeypad2 = 0x5A,
    /// Keypad usage 3.
    UIKeyboardHIDUsageKeypad3 = 0x5B,
    /// Keypad usage 4.
    UIKeyboardHIDUsageKeypad4 = 0x5C,
    /// Keypad usage 5.
    UIKeyboardHIDUsageKeypad5 = 0x5D,
    /// Keypad usage 6.
    UIKeyboardHIDUsageKeypad6 = 0x5E,
    /// Keypad usage 7.
    UIKeyboardHIDUsageKeypad7 = 0x5F,
    /// Keypad usage 8.
    UIKeyboardHIDUsageKeypad8 = 0x60,
    /// Keypad usage 9.
    UIKeyboardHIDUsageKeypad9 = 0x61,
    /// Keypad usage 0.
    UIKeyboardHIDUsageKeypad0 = 0x62,
    /// Keypad usage Period.
    UIKeyboardHIDUsageKeypadPeriod = 0x63,
    /// Keyboard usage NonUSBackslash.
    UIKeyboardHIDUsageKeyboardNonUSBackslash = 0x64,
    /// Keyboard usage Application.
    UIKeyboardHIDUsageKeyboardApplication = 0x65,
    /// Keyboard usage Power.
    UIKeyboardHIDUsageKeyboardPower = 0x66,
    /// Keypad usage EqualSign.
    UIKeyboardHIDUsageKeypadEqualSign = 0x67,
    /// Keyboard usage F13.
    UIKeyboardHIDUsageKeyboardF13 = 0x68,
    /// Keyboard usage F14.
    UIKeyboardHIDUsageKeyboardF14 = 0x69,
    /// Keyboard usage F15.
    UIKeyboardHIDUsageKeyboardF15 = 0x6A,
    /// Keyboard usage F16.
    UIKeyboardHIDUsageKeyboardF16 = 0x6B,
    /// Keyboard usage F17.
    UIKeyboardHIDUsageKeyboardF17 = 0x6C,
    /// Keyboard usage F18.
    UIKeyboardHIDUsageKeyboardF18 = 0x6D,
    /// Keyboard usage F19.
    UIKeyboardHIDUsageKeyboardF19 = 0x6E,
    /// Keyboard usage F20.
    UIKeyboardHIDUsageKeyboardF20 = 0x6F,
    /// Keyboard usage F21.
    UIKeyboardHIDUsageKeyboardF21 = 0x70,
    /// Keyboard usage F22.
    UIKeyboardHIDUsageKeyboardF22 = 0x71,
    /// Keyboard usage F23.
    UIKeyboardHIDUsageKeyboardF23 = 0x72,
    /// Keyboard usage F24.
    UIKeyboardHIDUsageKeyboardF24 = 0x73,
    /// Keyboard usage Execute.
    UIKeyboardHIDUsageKeyboardExecute = 0x74,
    /// Keyboard usage Help.
    UIKeyboardHIDUsageKeyboardHelp = 0x75,
    /// Keyboard usage Menu.
    UIKeyboardHIDUsageKeyboardMenu = 0x76,
    /// Keyboard usage Select.
    UIKeyboardHIDUsageKeyboardSelect = 0x77,
    /// Keyboard usage Stop.
    UIKeyboardHIDUsageKeyboardStop = 0x78,
    /// Keyboard usage Again.
    UIKeyboardHIDUsageKeyboardAgain = 0x79,
    /// Keyboard usage Undo.
    UIKeyboardHIDUsageKeyboardUndo = 0x7A,
    /// Keyboard usage Cut.
    UIKeyboardHIDUsageKeyboardCut = 0x7B,
    /// Keyboard usage Copy.
    UIKeyboardHIDUsageKeyboardCopy = 0x7C,
    /// Keyboard usage Paste.
    UIKeyboardHIDUsageKeyboardPaste = 0x7D,
    /// Keyboard usage Find.
    UIKeyboardHIDUsageKeyboardFind = 0x7E,
    /// Keyboard usage Mute.
    UIKeyboardHIDUsageKeyboardMute = 0x7F,
    /// Keyboard usage VolumeUp.
    UIKeyboardHIDUsageKeyboardVolumeUp = 0x80,
    /// Keyboard usage VolumeDown.
    UIKeyboardHIDUsageKeyboardVolumeDown = 0x81,
    /// Keyboard usage LockingCapsLock.
    UIKeyboardHIDUsageKeyboardLockingCapsLock = 0x82,
    /// Keyboard usage LockingNumLock.
    UIKeyboardHIDUsageKeyboardLockingNumLock = 0x83,
    /// Keyboard usage LockingScrollLock.
    UIKeyboardHIDUsageKeyboardLockingScrollLock = 0x84,
    /// Keypad usage Comma.
    UIKeyboardHIDUsageKeypadComma = 0x85,
    /// Keypad usage EqualSignAS400.
    UIKeyboardHIDUsageKeypadEqualSignAS400 = 0x86,
    /// Keyboard usage International1.
    UIKeyboardHIDUsageKeyboardInternational1 = 0x87,
    /// Keyboard usage International2.
    UIKeyboardHIDUsageKeyboardInternational2 = 0x88,
    /// Keyboard usage International3.
    UIKeyboardHIDUsageKeyboardInternational3 = 0x89,
    /// Keyboard usage International4.
    UIKeyboardHIDUsageKeyboardInternational4 = 0x8A,
    /// Keyboard usage International5.
    UIKeyboardHIDUsageKeyboardInternational5 = 0x8B,
    /// Keyboard usage International6.
    UIKeyboardHIDUsageKeyboardInternational6 = 0x8C,
    /// Keyboard usage International7.
    UIKeyboardHIDUsageKeyboardInternational7 = 0x8D,
    /// Keyboard usage International8.
    UIKeyboardHIDUsageKeyboardInternational8 = 0x8E,
    /// Keyboard usage International9.
    UIKeyboardHIDUsageKeyboardInternational9 = 0x8F,
    /// Keyboard usage LANG1.
    UIKeyboardHIDUsageKeyboardLANG1 = 0x90,
    /// Keyboard usage LANG2.
    UIKeyboardHIDUsageKeyboardLANG2 = 0x91,
    /// Keyboard usage LANG3.
    UIKeyboardHIDUsageKeyboardLANG3 = 0x92,
    /// Keyboard usage LANG4.
    UIKeyboardHIDUsageKeyboardLANG4 = 0x93,
    /// Keyboard usage LANG5.
    UIKeyboardHIDUsageKeyboardLANG5 = 0x94,
    /// Keyboard usage LANG6.
    UIKeyboardHIDUsageKeyboardLANG6 = 0x95,
    /// Keyboard usage LANG7.
    UIKeyboardHIDUsageKeyboardLANG7 = 0x96,
    /// Keyboard usage LANG8.
    UIKeyboardHIDUsageKeyboardLANG8 = 0x97,
    /// Keyboard usage LANG9.
    UIKeyboardHIDUsageKeyboardLANG9 = 0x98,
    /// Keyboard usage AlternateErase.
    UIKeyboardHIDUsageKeyboardAlternateErase = 0x99,
    /// Keyboard usage SysReqOrAttention.
    UIKeyboardHIDUsageKeyboardSysReqOrAttention = 0x9A,
    /// Keyboard usage Cancel.
    UIKeyboardHIDUsageKeyboardCancel = 0x9B,
    /// Keyboard usage Clear.
    UIKeyboardHIDUsageKeyboardClear = 0x9C,
    /// Keyboard usage Prior.
    UIKeyboardHIDUsageKeyboardPrior = 0x9D,
    /// Keyboard usage Return.
    UIKeyboardHIDUsageKeyboardReturn = 0x9E,
    /// Keyboard usage Separator.
    UIKeyboardHIDUsageKeyboardSeparator = 0x9F,
    /// Keyboard usage Out.
    UIKeyboardHIDUsageKeyboardOut = 0xA0,
    /// Keyboard usage Oper.
    UIKeyboardHIDUsageKeyboardOper = 0xA1,
    /// Keyboard usage ClearOrAgain.
    UIKeyboardHIDUsageKeyboardClearOrAgain = 0xA2,
    /// Keyboard usage CrSelOrProps.
    UIKeyboardHIDUsageKeyboardCrSelOrProps = 0xA3,
    /// Keyboard usage ExSel.
    UIKeyboardHIDUsageKeyboardExSel = 0xA4,
    /// Keyboard usage LeftControl.
    UIKeyboardHIDUsageKeyboardLeftControl = 0xE0,
    /// Keyboard usage LeftShift.
    UIKeyboardHIDUsageKeyboardLeftShift = 0xE1,
    /// Keyboard usage LeftAlt.
    UIKeyboardHIDUsageKeyboardLeftAlt = 0xE2,
    /// Keyboard usage LeftGUI.
    UIKeyboardHIDUsageKeyboardLeftGUI = 0xE3,
    /// Keyboard usage RightControl.
    UIKeyboardHIDUsageKeyboardRightControl = 0xE4,
    /// Keyboard usage RightShift.
    UIKeyboardHIDUsageKeyboardRightShift = 0xE5,
    /// Keyboard usage RightAlt.
    UIKeyboardHIDUsageKeyboardRightAlt = 0xE6,
    /// Keyboard usage RightGUI.
    UIKeyboardHIDUsageKeyboardRightGUI = 0xE7,
    /// Keyboard usage Reserved.
    UIKeyboardHIDUsageKeyboard_Reserved = 0xFFFF,
    /// Another name for KeyboardLANG1.
    UIKeyboardHIDUsageKeyboardHangul = UIKeyboardHIDUsageKeyboardLANG1,
    /// Another name for KeyboardLANG2.
    UIKeyboardHIDUsageKeyboardHanja = UIKeyboardHIDUsageKeyboardLANG2,
    /// Another name for KeyboardLANG1.
    UIKeyboardHIDUsageKeyboardKanaSwitch = UIKeyboardHIDUsageKeyboardLANG1,
    /// Another name for KeyboardLANG2.
    UIKeyboardHIDUsageKeyboardAlphanumericSwitch = UIKeyboardHIDUsageKeyboardLANG2,
    /// Another name for KeyboardLANG3.
    UIKeyboardHIDUsageKeyboardKatakana = UIKeyboardHIDUsageKeyboardLANG3,
    /// Another name for KeyboardLANG4.
    UIKeyboardHIDUsageKeyboardHiragana = UIKeyboardHIDUsageKeyboardLANG4,
    /// Another name for KeyboardLANG5.
    UIKeyboardHIDUsageKeyboardZenkakuHankakuKanji = UIKeyboardHIDUsageKeyboardLANG5,
} API_AVAILABLE(tvos(13.4)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
