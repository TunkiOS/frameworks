/// Keyboard and mouse state, key codes and the classic event record.
#ifndef __EVENTS__
#define __EVENTS__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

#pragma pack(push, 2)

/// The event kind type.
typedef UInt16 EventKind;

/// The event mask type.
typedef UInt16 EventMask;

/// Constants.
enum {
    /// Null event.
    nullEvent = 0,
    /// Mouse down.
    mouseDown = 1,
    /// Mouse up.
    mouseUp = 2,
    /// Key down.
    keyDown = 3,
    /// Key up.
    keyUp = 4,
    /// Auto key.
    autoKey = 5,
    /// Update evt.
    updateEvt = 6,
    /// Disk evt.
    diskEvt = 7,
    /// Activate evt.
    activateEvt = 8,
    /// Os evt.
    osEvt = 15,
    /// High level event.
    kHighLevelEvent = 23
};

/// Constants.
enum {
    /// M down mask.
    mDownMask = 1 << mouseDown,
    /// M up mask.
    mUpMask = 1 << mouseUp,
    /// Key down mask.
    keyDownMask = 1 << keyDown,
    /// Key up mask.
    keyUpMask = 1 << keyUp,
    /// Auto key mask.
    autoKeyMask = 1 << autoKey,
    /// Update mask.
    updateMask = 1 << updateEvt,
    /// Disk mask.
    diskMask = 1 << diskEvt,
    /// Activ mask.
    activMask = 1 << activateEvt,
    /// High level event mask.
    highLevelEventMask = 0x0400,
    /// Os mask.
    osMask = 1 << osEvt,
    /// Every event.
    everyEvent = 0xFFFF
};

/// Constants.
enum {
    /// Char code mask.
    charCodeMask = 0x000000FF,
    /// Key code mask.
    keyCodeMask = 0x0000FF00,
    /// Adb addr mask.
    adbAddrMask = 0x00FF0000,
    /// Os evt message mask.
    osEvtMessageMask = -16777216
};

/// Constants.
enum {
    /// Mouse moved message.
    mouseMovedMessage = 0x00FA,
    /// Suspend resume message.
    suspendResumeMessage = 0x0001
};

/// Constants.
enum {
    /// Resume flag.
    resumeFlag = 1
};

/// The event modifiers type.
typedef UInt16 EventModifiers;

/// Constants.
enum {
    /// Active flag bit.
    activeFlagBit = 0,
    /// Btn state bit.
    btnStateBit = 7,
    /// Cmd key bit.
    cmdKeyBit = 8,
    /// Shift key bit.
    shiftKeyBit = 9,
    /// Alpha lock bit.
    alphaLockBit = 10,
    /// Option key bit.
    optionKeyBit = 11,
    /// Control key bit.
    controlKeyBit = 12,
    /// Right shift key bit.
    rightShiftKeyBit = 13,
    /// Right option key bit.
    rightOptionKeyBit = 14,
    /// Right control key bit.
    rightControlKeyBit = 15
};

/// Constants.
enum {
    /// Active flag.
    activeFlag = 1 << activeFlagBit,
    /// Btn state.
    btnState = 1 << btnStateBit,
    /// Cmd key.
    cmdKey = 1 << cmdKeyBit,
    /// Shift key.
    shiftKey = 1 << shiftKeyBit,
    /// Alpha lock.
    alphaLock = 1 << alphaLockBit,
    /// Option key.
    optionKey = 1 << optionKeyBit,
    /// Control key.
    controlKey = 1 << controlKeyBit,
    /// Right shift key.
    rightShiftKey = 1 << rightShiftKeyBit,
    /// Right option key.
    rightOptionKey = 1 << rightOptionKeyBit,
    /// Right control key.
    rightControlKey = 1 << rightControlKeyBit
};

/// Constants.
enum {
    /// Null char code.
    kNullCharCode = 0,
    /// Home char code.
    kHomeCharCode = 1,
    /// Enter char code.
    kEnterCharCode = 3,
    /// End char code.
    kEndCharCode = 4,
    /// Help char code.
    kHelpCharCode = 5,
    /// Bell char code.
    kBellCharCode = 7,
    /// Backspace char code.
    kBackspaceCharCode = 8,
    /// Tab char code.
    kTabCharCode = 9,
    /// Line feed char code.
    kLineFeedCharCode = 10,
    /// Vertical tab char code.
    kVerticalTabCharCode = 11,
    /// Page up char code.
    kPageUpCharCode = 11,
    /// Form feed char code.
    kFormFeedCharCode = 12,
    /// Page down char code.
    kPageDownCharCode = 12,
    /// Return char code.
    kReturnCharCode = 13,
    /// Function key char code.
    kFunctionKeyCharCode = 16,
    /// Command char code.
    kCommandCharCode = 17,
    /// Check char code.
    kCheckCharCode = 18,
    /// Diamond char code.
    kDiamondCharCode = 19,
    /// Apple logo char code.
    kAppleLogoCharCode = 20,
    /// Escape char code.
    kEscapeCharCode = 27,
    /// Clear char code.
    kClearCharCode = 27,
    /// Left arrow char code.
    kLeftArrowCharCode = 28,
    /// Right arrow char code.
    kRightArrowCharCode = 29,
    /// Up arrow char code.
    kUpArrowCharCode = 30,
    /// Down arrow char code.
    kDownArrowCharCode = 31,
    /// Space char code.
    kSpaceCharCode = 32,
    /// Delete char code.
    kDeleteCharCode = 127,
    /// Bullet char code.
    kBulletCharCode = 165,
    /// Non breaking space char code.
    kNonBreakingSpaceCharCode = 202
};

/// Constants.
enum {
    /// Shift unicode.
    kShiftUnicode = 0x21E7,
    /// Control unicode.
    kControlUnicode = 0x2303,
    /// Option unicode.
    kOptionUnicode = 0x2325,
    /// Command unicode.
    kCommandUnicode = 0x2318,
    /// Pencil unicode.
    kPencilUnicode = 0x270E,
    /// Pencil left unicode.
    kPencilLeftUnicode = 0xF802,
    /// Check unicode.
    kCheckUnicode = 0x2713,
    /// Diamond unicode.
    kDiamondUnicode = 0x25C6,
    /// Bullet unicode.
    kBulletUnicode = 0x2022,
    /// Apple logo unicode.
    kAppleLogoUnicode = 0xF8FF
};

/// VK ANSI values.
enum {
    /// VK ANSI: a.
    kVK_ANSI_A = 0x00,
    /// VK ANSI: s.
    kVK_ANSI_S = 0x01,
    /// VK ANSI: d.
    kVK_ANSI_D = 0x02,
    /// VK ANSI: f.
    kVK_ANSI_F = 0x03,
    /// VK ANSI: h.
    kVK_ANSI_H = 0x04,
    /// VK ANSI: g.
    kVK_ANSI_G = 0x05,
    /// VK ANSI: z.
    kVK_ANSI_Z = 0x06,
    /// VK ANSI: x.
    kVK_ANSI_X = 0x07,
    /// VK ANSI: c.
    kVK_ANSI_C = 0x08,
    /// VK ANSI: v.
    kVK_ANSI_V = 0x09,
    /// VK ANSI: b.
    kVK_ANSI_B = 0x0B,
    /// VK ANSI: q.
    kVK_ANSI_Q = 0x0C,
    /// VK ANSI: w.
    kVK_ANSI_W = 0x0D,
    /// VK ANSI: e.
    kVK_ANSI_E = 0x0E,
    /// VK ANSI: r.
    kVK_ANSI_R = 0x0F,
    /// VK ANSI: y.
    kVK_ANSI_Y = 0x10,
    /// VK ANSI: t.
    kVK_ANSI_T = 0x11,
    /// VK ANSI: 1.
    kVK_ANSI_1 = 0x12,
    /// VK ANSI: 2.
    kVK_ANSI_2 = 0x13,
    /// VK ANSI: 3.
    kVK_ANSI_3 = 0x14,
    /// VK ANSI: 4.
    kVK_ANSI_4 = 0x15,
    /// VK ANSI: 6.
    kVK_ANSI_6 = 0x16,
    /// VK ANSI: 5.
    kVK_ANSI_5 = 0x17,
    /// VK ANSI: equal.
    kVK_ANSI_Equal = 0x18,
    /// VK ANSI: 9.
    kVK_ANSI_9 = 0x19,
    /// VK ANSI: 7.
    kVK_ANSI_7 = 0x1A,
    /// VK ANSI: minus.
    kVK_ANSI_Minus = 0x1B,
    /// VK ANSI: 8.
    kVK_ANSI_8 = 0x1C,
    /// VK ANSI: 0.
    kVK_ANSI_0 = 0x1D,
    /// VK ANSI: right bracket.
    kVK_ANSI_RightBracket = 0x1E,
    /// VK ANSI: o.
    kVK_ANSI_O = 0x1F,
    /// VK ANSI: u.
    kVK_ANSI_U = 0x20,
    /// VK ANSI: left bracket.
    kVK_ANSI_LeftBracket = 0x21,
    /// VK ANSI: i.
    kVK_ANSI_I = 0x22,
    /// VK ANSI: p.
    kVK_ANSI_P = 0x23,
    /// VK ANSI: l.
    kVK_ANSI_L = 0x25,
    /// VK ANSI: j.
    kVK_ANSI_J = 0x26,
    /// VK ANSI: quote.
    kVK_ANSI_Quote = 0x27,
    /// VK ANSI: k.
    kVK_ANSI_K = 0x28,
    /// VK ANSI: semicolon.
    kVK_ANSI_Semicolon = 0x29,
    /// VK ANSI: backslash.
    kVK_ANSI_Backslash = 0x2A,
    /// VK ANSI: comma.
    kVK_ANSI_Comma = 0x2B,
    /// VK ANSI: slash.
    kVK_ANSI_Slash = 0x2C,
    /// VK ANSI: n.
    kVK_ANSI_N = 0x2D,
    /// VK ANSI: m.
    kVK_ANSI_M = 0x2E,
    /// VK ANSI: period.
    kVK_ANSI_Period = 0x2F,
    /// VK ANSI: grave.
    kVK_ANSI_Grave = 0x32,
    /// VK ANSI: keypad decimal.
    kVK_ANSI_KeypadDecimal = 0x41,
    /// VK ANSI: keypad multiply.
    kVK_ANSI_KeypadMultiply = 0x43,
    /// VK ANSI: keypad plus.
    kVK_ANSI_KeypadPlus = 0x45,
    /// VK ANSI: keypad clear.
    kVK_ANSI_KeypadClear = 0x47,
    /// VK ANSI: keypad divide.
    kVK_ANSI_KeypadDivide = 0x4B,
    /// VK ANSI: keypad enter.
    kVK_ANSI_KeypadEnter = 0x4C,
    /// VK ANSI: keypad minus.
    kVK_ANSI_KeypadMinus = 0x4E,
    /// VK ANSI: keypad equals.
    kVK_ANSI_KeypadEquals = 0x51,
    /// VK ANSI: keypad 0.
    kVK_ANSI_Keypad0 = 0x52,
    /// VK ANSI: keypad 1.
    kVK_ANSI_Keypad1 = 0x53,
    /// VK ANSI: keypad 2.
    kVK_ANSI_Keypad2 = 0x54,
    /// VK ANSI: keypad 3.
    kVK_ANSI_Keypad3 = 0x55,
    /// VK ANSI: keypad 4.
    kVK_ANSI_Keypad4 = 0x56,
    /// VK ANSI: keypad 5.
    kVK_ANSI_Keypad5 = 0x57,
    /// VK ANSI: keypad 6.
    kVK_ANSI_Keypad6 = 0x58,
    /// VK ANSI: keypad 7.
    kVK_ANSI_Keypad7 = 0x59,
    /// VK ANSI: keypad 8.
    kVK_ANSI_Keypad8 = 0x5B,
    /// VK ANSI: keypad 9.
    kVK_ANSI_Keypad9 = 0x5C
};

/// VK values.
enum {
    /// VK: return.
    kVK_Return = 0x24,
    /// VK: tab.
    kVK_Tab = 0x30,
    /// VK: space.
    kVK_Space = 0x31,
    /// VK: delete.
    kVK_Delete = 0x33,
    /// VK: escape.
    kVK_Escape = 0x35,
    /// VK: command.
    kVK_Command = 0x37,
    /// VK: shift.
    kVK_Shift = 0x38,
    /// VK: caps lock.
    kVK_CapsLock = 0x39,
    /// VK: option.
    kVK_Option = 0x3A,
    /// VK: control.
    kVK_Control = 0x3B,
    /// VK: right command.
    kVK_RightCommand = 0x36,
    /// VK: right shift.
    kVK_RightShift = 0x3C,
    /// VK: right option.
    kVK_RightOption = 0x3D,
    /// VK: right control.
    kVK_RightControl = 0x3E,
    /// VK: function.
    kVK_Function = 0x3F,
    /// VK: f 17.
    kVK_F17 = 0x40,
    /// VK: volume up.
    kVK_VolumeUp = 0x48,
    /// VK: volume down.
    kVK_VolumeDown = 0x49,
    /// VK: mute.
    kVK_Mute = 0x4A,
    /// VK: f 18.
    kVK_F18 = 0x4F,
    /// VK: f 19.
    kVK_F19 = 0x50,
    /// VK: f 20.
    kVK_F20 = 0x5A,
    /// VK: f 5.
    kVK_F5 = 0x60,
    /// VK: f 6.
    kVK_F6 = 0x61,
    /// VK: f 7.
    kVK_F7 = 0x62,
    /// VK: f 3.
    kVK_F3 = 0x63,
    /// VK: f 8.
    kVK_F8 = 0x64,
    /// VK: f 9.
    kVK_F9 = 0x65,
    /// VK: f 11.
    kVK_F11 = 0x67,
    /// VK: f 13.
    kVK_F13 = 0x69,
    /// VK: f 16.
    kVK_F16 = 0x6A,
    /// VK: f 14.
    kVK_F14 = 0x6B,
    /// VK: f 10.
    kVK_F10 = 0x6D,
    /// VK: contextual menu.
    kVK_ContextualMenu = 0x6E,
    /// VK: f 12.
    kVK_F12 = 0x6F,
    /// VK: f 15.
    kVK_F15 = 0x71,
    /// VK: help.
    kVK_Help = 0x72,
    /// VK: home.
    kVK_Home = 0x73,
    /// VK: page up.
    kVK_PageUp = 0x74,
    /// VK: forward delete.
    kVK_ForwardDelete = 0x75,
    /// VK: f 4.
    kVK_F4 = 0x76,
    /// VK: end.
    kVK_End = 0x77,
    /// VK: f 2.
    kVK_F2 = 0x78,
    /// VK: page down.
    kVK_PageDown = 0x79,
    /// VK: f 1.
    kVK_F1 = 0x7A,
    /// VK: left arrow.
    kVK_LeftArrow = 0x7B,
    /// VK: right arrow.
    kVK_RightArrow = 0x7C,
    /// VK: down arrow.
    kVK_DownArrow = 0x7D,
    /// VK: up arrow.
    kVK_UpArrow = 0x7E
};

/// Constants.
enum {
    /// VK ISO section.
    kVK_ISO_Section = 0x0A
};

/// VK JIS values.
enum {
    /// VK JIS: yen.
    kVK_JIS_Yen = 0x5D,
    /// VK JIS: underscore.
    kVK_JIS_Underscore = 0x5E,
    /// VK JIS: keypad comma.
    kVK_JIS_KeypadComma = 0x5F,
    /// VK JIS: eisu.
    kVK_JIS_Eisu = 0x66,
    /// VK JIS: kana.
    kVK_JIS_Kana = 0x68
};

/// The layout of an event record.
struct EventRecord {
    /// What.
    EventKind what;
    /// Message.
    unsigned long message;
    /// When.
    UInt32 when;
    /// Where.
    Point where;
    /// Modifiers.
    EventModifiers modifiers;
};

/// The event record record.
typedef struct EventRecord EventRecord;

/// The callback signature for FKEY.
typedef void (*FKEYProcPtr)(void);

/// A universal procedure pointer to an  callback.
typedef FKEYProcPtr FKEYUPP;

/// Performs the button operation.
extern Boolean Button(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_6;

/// The key map type.
typedef BigEndianUInt32 KeyMap[4];

/// The key map byte array type.
typedef UInt8 KeyMapByteArray[16];

/// Gets keys.
extern void GetKeys(KeyMap theKeys) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Constants.
enum {
    /// Network evt.
    networkEvt = 10,
    /// Driver evt.
    driverEvt = 11,
    /// App 1 evt.
    app1Evt = 12,
    /// App 2 evt.
    app2Evt = 13,
    /// App 3 evt.
    app3Evt = 14,
    /// App 4 evt.
    app4Evt = 15,
    /// Network mask.
    networkMask = 0x0400,
    /// Driver mask.
    driverMask = 0x0800,
    /// App 1 mask.
    app1Mask = 0x1000,
    /// App 2 mask.
    app2Mask = 0x2000,
    /// App 3 mask.
    app3Mask = 0x4000,
    /// App 4 mask.
    app4Mask = 0x8000
};

/// The layout of an ev q el.
struct EvQEl {
    /// Q link.
    QElemPtr qLink;
    /// Q type.
    SInt16 qType;
    /// Evt q what.
    EventKind evtQWhat;
    /// Evt q message.
    unsigned long evtQMessage;
    /// Evt q when.
    UInt32 evtQWhen;
    /// Evt q where.
    Point evtQWhere;
    /// Evt q modifiers.
    EventModifiers evtQModifiers;
};

/// The ev q el record.
typedef struct EvQEl EvQEl;

/// A pointer to a ev q el.
typedef EvQEl *EvQElPtr;

/// The callback signature for get next event filter.
typedef void (*GetNextEventFilterProcPtr)(EventRecord *theEvent, Boolean *result);

/// A universal procedure pointer to a get next event filter callback.
typedef GetNextEventFilterProcPtr GetNextEventFilterUPP;

/// A universal procedure pointer to a GNE filter callback.
typedef GetNextEventFilterUPP GNEFilterUPP;

/// Flushes events.
extern void FlushEvents(EventMask whichMask, EventMask stopMask) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_6;

/// Reports whether cmd char.
extern Boolean IsCmdChar(const EventRecord *event, short test) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER_BUT_DEPRECATED_IN_MAC_OS_X_VERSION_10_6;

/// Gets key thresh (LM).
extern SInt16 LMGetKeyThresh(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets key rep thresh (LM).
extern SInt16 LMGetKeyRepThresh(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets kbd last (LM).
extern UInt8 LMGetKbdLast(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Gets kbd type (LM).
extern UInt8 LMGetKbdType(void) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

#if !__LP64__

// The original Event Manager of the 32-bit Toolbox.

/// The next event of a mask, waiting up to a number of ticks; a mouse-moved event when the mouse leaves a region.
extern Boolean WaitNextEvent(EventMask eventMask, EventRecord *theEvent, UInt32 sleep, RgnHandle mouseRgn);

/// The next event of a mask, without waiting.
extern Boolean GetNextEvent(EventMask eventMask, EventRecord *theEvent);

/// The next event of a mask, left in the queue.
extern Boolean EventAvail(EventMask eventMask, EventRecord *theEvent);

/// Posts an event of a kind and message, with the time, mouse and modifiers now.
extern OSErr PostEvent(EventKind eventNum, UInt32 eventMsg);

/// Sets which kinds of event PostEvent posts.
extern void SetEventMask(EventMask value);

/// An update event for the front-most window that needs drawing.
extern Boolean CheckUpdate(EventRecord *theEvent);

/// The mouse location in global coordinates.
extern void GetGlobalMouse(Point *globalMouse);

/// The mouse location in the current port's coordinates.
extern void GetMouse(Point *mouseLoc);

/// Whether the mouse button is still down, with no mouse event waiting.
extern Boolean StillDown(void);

/// Takes a waiting mouse-up event, or answers whether the button is still down.
extern Boolean WaitMouseUp(void);

/// The longest time, in ticks, between the clicks of a double click.
extern UInt32 GetDblTime(void);

/// The time, in ticks, between blinks of the insertion point.
extern UInt32 GetCaretTime(void);

/// The character a virtual key code types, with the modifiers in the
/// code's high byte.
extern UInt32 KeyTranslate(const void *transData, UInt16 keycode, UInt32 *state);

/// Sets the ticks a key is held before it repeats.
extern void LMSetKeyThresh(SInt16 value);

/// Sets the ticks between repeats of a held key.
extern void LMSetKeyRepThresh(SInt16 value);

/// Sets the type of the keyboard last used.
extern void LMSetKbdLast(UInt8 value);

/// Sets the type of the keyboard.
extern void LMSetKbdType(UInt8 value);

/// Reads TextEdit's redrawing setting.
extern UInt8 LMGetWordRedraw(void);

/// Sets TextEdit's redrawing setting.
extern void LMSetWordRedraw(UInt8 value);

#endif /* !__LP64__ */

#pragma pack(pop)

#ifdef __cplusplus
}
#endif

#endif /* __EVENTS__ */
