// The text input constants: exported data, which Swift cannot define. The
// input source type is in TextInputSources.swift.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if !defined(__APPLE__) || TARGET_OS_OSX
#include <HIToolbox/HIToolbox.h>

// The constants hold the strings the system's do: several property keys are
// spelled with the older "TSMInputSourceProperty" prefix.
#if defined(__APPLE__)
CFStringRef IMKTextOrientationName = CFSTR("IMKTextOrientation");
const CFStringRef kTISPropertyInputSourceCategory = CFSTR("TISPropertyInputSourceCategory");
const CFStringRef kTISPropertyInputSourceType = CFSTR("TISPropertyInputSourceType");
const CFStringRef kTISPropertyInputSourceIsASCIICapable = CFSTR("TISPropertyInputSourceIsASCIICapable");
const CFStringRef kTISPropertyInputSourceIsEnableCapable = CFSTR("TISPropertyInputSourceIsEnableCapable");
const CFStringRef kTISPropertyInputSourceIsSelectCapable = CFSTR("TISPropertyInputSourceIsSelectCapable");
const CFStringRef kTISPropertyInputSourceIsEnabled = CFSTR("TSMInputSourcePropertyIsEnabled");
const CFStringRef kTISPropertyInputSourceIsSelected = CFSTR("TSMInputSourcePropertyIsSelected");
const CFStringRef kTISPropertyInputSourceID = CFSTR("TISPropertyInputSourceID");
const CFStringRef kTISPropertyBundleID = CFSTR("TSMInputSourcePropertyBundleID");
const CFStringRef kTISPropertyInputModeID = CFSTR("TSMInputSourcePropertyInputMode");
const CFStringRef kTISPropertyLocalizedName = CFSTR("TSMInputSourcePropertyLocalizedName");
const CFStringRef kTISPropertyInputSourceLanguages = CFSTR("TISPropertyInputSourceLanguages");
const CFStringRef kTISPropertyUnicodeKeyLayoutData = CFSTR("TISPropertyUnicodeKeyLayoutData");
const CFStringRef kTISPropertyIconRef = CFSTR("TISPropertyIconRef");
const CFStringRef kTISPropertyIconImageURL = CFSTR("TISPropertyIconImageURL");
const CFStringRef kTISCategoryKeyboardInputSource = CFSTR("TISCategoryKeyboardInputSource");
const CFStringRef kTISCategoryPaletteInputSource = CFSTR("TISCategoryPaletteInputSource");
const CFStringRef kTISCategoryInkInputSource = CFSTR("TISCategoryInkInputSource");
const CFStringRef kTISTypeKeyboardLayout = CFSTR("TISTypeKeyboardLayout");
const CFStringRef kTISTypeKeyboardInputMethodWithoutModes = CFSTR("TISTypeKeyboardInputMethodWithoutModes");
const CFStringRef kTISTypeKeyboardInputMethodModeEnabled = CFSTR("TISTypeKeyboardInputMethodModeEnabled");
const CFStringRef kTISTypeKeyboardInputMode = CFSTR("TISTypeKeyboardInputMode");
const CFStringRef kTISTypeCharacterPalette = CFSTR("TISTypeCharacterPalette");
const CFStringRef kTISTypeKeyboardViewer = CFSTR("TISTypeKeyboardViewer");
const CFStringRef kTISTypeInk = CFSTR("TISTypeInk");
const CFStringRef kTISNotifySelectedKeyboardInputSourceChanged = CFSTR("com.apple.Carbon.TISNotifySelectedKeyboardInputSourceChanged");
const CFStringRef kTISNotifyEnabledKeyboardInputSourcesChanged = CFSTR("com.apple.Carbon.TISNotifyEnabledKeyboardInputSourcesChanged");
#else
// The portable Core Foundation makes constant strings at run time, so each
// constant is a variable under the exported name, filled in when the library
// loads.
#define TEXT_INPUT_STRINGS(X) \
    X(IMKTextOrientationName, "IMKTextOrientation") \
    X(kTISPropertyInputSourceCategory, "TISPropertyInputSourceCategory") \
    X(kTISPropertyInputSourceType, "TISPropertyInputSourceType") \
    X(kTISPropertyInputSourceIsASCIICapable, "TISPropertyInputSourceIsASCIICapable") \
    X(kTISPropertyInputSourceIsEnableCapable, "TISPropertyInputSourceIsEnableCapable") \
    X(kTISPropertyInputSourceIsSelectCapable, "TISPropertyInputSourceIsSelectCapable") \
    X(kTISPropertyInputSourceIsEnabled, "TSMInputSourcePropertyIsEnabled") \
    X(kTISPropertyInputSourceIsSelected, "TSMInputSourcePropertyIsSelected") \
    X(kTISPropertyInputSourceID, "TISPropertyInputSourceID") \
    X(kTISPropertyBundleID, "TSMInputSourcePropertyBundleID") \
    X(kTISPropertyInputModeID, "TSMInputSourcePropertyInputMode") \
    X(kTISPropertyLocalizedName, "TSMInputSourcePropertyLocalizedName") \
    X(kTISPropertyInputSourceLanguages, "TISPropertyInputSourceLanguages") \
    X(kTISPropertyUnicodeKeyLayoutData, "TISPropertyUnicodeKeyLayoutData") \
    X(kTISPropertyIconRef, "TISPropertyIconRef") \
    X(kTISPropertyIconImageURL, "TISPropertyIconImageURL") \
    X(kTISCategoryKeyboardInputSource, "TISCategoryKeyboardInputSource") \
    X(kTISCategoryPaletteInputSource, "TISCategoryPaletteInputSource") \
    X(kTISCategoryInkInputSource, "TISCategoryInkInputSource") \
    X(kTISTypeKeyboardLayout, "TISTypeKeyboardLayout") \
    X(kTISTypeKeyboardInputMethodWithoutModes, "TISTypeKeyboardInputMethodWithoutModes") \
    X(kTISTypeKeyboardInputMethodModeEnabled, "TISTypeKeyboardInputMethodModeEnabled") \
    X(kTISTypeKeyboardInputMode, "TISTypeKeyboardInputMode") \
    X(kTISTypeCharacterPalette, "TISTypeCharacterPalette") \
    X(kTISTypeKeyboardViewer, "TISTypeKeyboardViewer") \
    X(kTISTypeInk, "TISTypeInk") \
    X(kTISNotifySelectedKeyboardInputSourceChanged, "com.apple.Carbon.TISNotifySelectedKeyboardInputSourceChanged") \
    X(kTISNotifyEnabledKeyboardInputSourcesChanged, "com.apple.Carbon.TISNotifyEnabledKeyboardInputSourcesChanged")

#define DECLARE(name, value) CFStringRef HIToolboxText_##name __asm__(#name);
TEXT_INPUT_STRINGS(DECLARE)

#define ASSIGN(name, value) HIToolboxText_##name = CFSTR(value);
__attribute__((constructor)) static void HIToolboxTextInputStrings(void) {
    TEXT_INPUT_STRINGS(ASSIGN)
}
#endif
#endif
