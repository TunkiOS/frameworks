/// Physical keyboard types and keyboard layout resources.
#ifndef __KEYBOARDS__
#define __KEYBOARDS__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The physical keyboard layout type type.
typedef OSType PhysicalKeyboardLayoutType;

/// Keyboard values.
enum {
    /// Keyboard: JIS.
    kKeyboardJIS = 'JIS ',
    /// Keyboard: ANSI.
    kKeyboardANSI = 'ANSI',
    /// Keyboard: ISO.
    kKeyboardISO = 'ISO ',
    /// Keyboard: unknown.
    kKeyboardUnknown = 1061109567
};

/// The opaque struct behind a keyboard layout ref reference.
struct OpaqueKeyboardLayoutRef;

/// An opaque reference to a keyboard layout.
typedef struct OpaqueKeyboardLayoutRef *KeyboardLayoutRef;

/// The keyboard layout property tag type.
typedef UInt32 KeyboardLayoutPropertyTag;

/// Constants.
enum {
    /// KLKCHR data.
    kKLKCHRData = 0,
    /// K luchr data.
    kKLuchrData = 1,
    /// KL identifier.
    kKLIdentifier = 2,
    /// KL icon.
    kKLIcon = 3,
    /// KL localized name.
    kKLLocalizedName = 4,
    /// KL name.
    kKLName = 5,
    /// KL group identifier.
    kKLGroupIdentifier = 6,
    /// KL kind.
    kKLKind = 7,
    /// KL language code.
    kKLLanguageCode = 9
};

/// The keyboard layout kind type.
typedef SInt32 KeyboardLayoutKind;

/// Constants.
enum {
    /// KLKCH ruchr kind.
    kKLKCHRuchrKind = 0,
    /// KLKCHR kind.
    kKLKCHRKind = 1,
    /// K luchr kind.
    kKLuchrKind = 2
};

/// The keyboard layout identifier type.
typedef SInt32 KeyboardLayoutIdentifier;

/// Constants.
enum {
    /// KLUS keyboard.
    kKLUSKeyboard = 0
};

/// Gets layout type (KB).
extern PhysicalKeyboardLayoutType KBGetLayoutType(SInt16 iKeyboardType) AVAILABLE_MAC_OS_X_VERSION_10_0_AND_LATER;

/// Constants.
enum {
    /// Keyboard dispatch.
    _KeyboardDispatch = 0xAA7A
};

/// Gestalt values.
enum {
    /// Gestalt: keyboards attr.
    gestaltKeyboardsAttr = 'kbds',
    /// Gestalt: KBPS 2 keyboards.
    gestaltKBPS2Keyboards = 1,
    /// Gestalt: KBPS 2 set ID to any.
    gestaltKBPS2SetIDToAny = 2,
    /// Gestalt: KBPS 2 set translation table.
    gestaltKBPS2SetTranslationTable = 4
};

/// Err values.
enum {
    /// Err: KBPS 2 keyboard not available.
    errKBPS2KeyboardNotAvailable = -30850,
    /// Err: KB illigal parameters.
    errKBIlligalParameters = -30851,
    /// Err: KB fail setting ID.
    errKBFailSettingID = -30852,
    /// Err: KB fail setting translation table.
    errKBFailSettingTranslationTable = -30853,
    /// Err: KB fail write preference.
    errKBFailWritePreference = -30854
};

#if !__LP64__

/// Counts the keyboard layouts.
extern OSStatus KLGetKeyboardLayoutCount(CFIndex *oCount);

/// Gets the keyboard layout at an index from 0.
extern OSStatus KLGetKeyboardLayoutAtIndex(CFIndex iIndex, KeyboardLayoutRef *oKeyboardLayout);

/// Gets the keyboard layout with an identifier.
extern OSStatus KLGetKeyboardLayoutWithIdentifier(KeyboardLayoutIdentifier iIdentifier, KeyboardLayoutRef *oKeyboardLayout);

/// Gets the keyboard layout with a name that isn't localized.
extern OSStatus KLGetKeyboardLayoutWithName(CFStringRef iName, KeyboardLayoutRef *oKeyboardLayout);

/// Gets the keyboard layout keys are typed with.
extern OSStatus KLGetCurrentKeyboardLayout(KeyboardLayoutRef *oKeyboardLayout);

/// Makes a keyboard layout the one keys are typed with.
extern OSStatus KLSetCurrentKeyboardLayout(KeyboardLayoutRef iKeyboardLayout);

/// Reads a property of a keyboard layout: a pointer the layout keeps, or
/// a number in the pointer's place.
extern OSStatus KLGetKeyboardLayoutProperty(KeyboardLayoutRef iKeyboardLayout, KeyboardLayoutPropertyTag iPropertyTag, const void **oValue);

/// Changes the keyboard script; there is one, so it does nothing.
extern void KeyScript(short code);

#endif /* !__LP64__ */

#ifdef __cplusplus
}
#endif

#endif /* __KEYBOARDS__ */
