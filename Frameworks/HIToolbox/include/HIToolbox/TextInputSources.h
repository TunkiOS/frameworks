/// Text input sources: keyboard layouts, input methods and their properties.
#ifndef __TEXTINPUTSOURCES__
#define __TEXTINPUTSOURCES__

#include <HIToolbox/HIToolboxDependencies.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The opaque struct behind a TIS input source reference.
struct __TISInputSource;

/// An opaque reference to a TIS input source.
typedef struct __TISInputSource *TISInputSourceRef;

/// Gets type ID (TIS input source).
extern CFTypeID TISInputSourceGetTypeID(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source category.
extern const CFStringRef kTISPropertyInputSourceCategory AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source type.
extern const CFStringRef kTISPropertyInputSourceType AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source is ASCII capable.
extern const CFStringRef kTISPropertyInputSourceIsASCIICapable AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source is enable capable.
extern const CFStringRef kTISPropertyInputSourceIsEnableCapable AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source is select capable.
extern const CFStringRef kTISPropertyInputSourceIsSelectCapable AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source is enabled.
extern const CFStringRef kTISPropertyInputSourceIsEnabled AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source is selected.
extern const CFStringRef kTISPropertyInputSourceIsSelected AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source ID.
extern const CFStringRef kTISPropertyInputSourceID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property bundle ID.
extern const CFStringRef kTISPropertyBundleID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input mode ID.
extern const CFStringRef kTISPropertyInputModeID AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property localized name.
extern const CFStringRef kTISPropertyLocalizedName AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property input source languages.
extern const CFStringRef kTISPropertyInputSourceLanguages AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property unicode key layout data.
extern const CFStringRef kTISPropertyUnicodeKeyLayoutData AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property icon ref.
extern const CFStringRef kTISPropertyIconRef AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS property icon image URL.
extern const CFStringRef kTISPropertyIconImageURL AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS category keyboard input source.
extern const CFStringRef kTISCategoryKeyboardInputSource AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS category palette input source.
extern const CFStringRef kTISCategoryPaletteInputSource AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS category ink input source.
extern const CFStringRef kTISCategoryInkInputSource AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type keyboard layout.
extern const CFStringRef kTISTypeKeyboardLayout AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type keyboard input method without modes.
extern const CFStringRef kTISTypeKeyboardInputMethodWithoutModes AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type keyboard input method mode enabled.
extern const CFStringRef kTISTypeKeyboardInputMethodModeEnabled AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type keyboard input mode.
extern const CFStringRef kTISTypeKeyboardInputMode AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type character palette.
extern const CFStringRef kTISTypeCharacterPalette AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type keyboard viewer.
extern const CFStringRef kTISTypeKeyboardViewer AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS type ink.
extern const CFStringRef kTISTypeInk AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Gets input source property (TIS).
extern void *TISGetInputSourceProperty(TISInputSourceRef inputSource, CFStringRef propertyKey) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Creates input source list (TIS).
extern CFArrayRef TISCreateInputSourceList(CFDictionaryRef properties, Boolean includeAllInstalled) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies current keyboard input source (TIS).
extern TISInputSourceRef TISCopyCurrentKeyboardInputSource(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies current keyboard layout input source (TIS).
extern TISInputSourceRef TISCopyCurrentKeyboardLayoutInputSource(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies current ASCII capable keyboard input source (TIS).
extern TISInputSourceRef TISCopyCurrentASCIICapableKeyboardInputSource(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies current ASCII capable keyboard layout input source (TIS).
extern TISInputSourceRef TISCopyCurrentASCIICapableKeyboardLayoutInputSource(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies input source for language (TIS).
extern TISInputSourceRef TISCopyInputSourceForLanguage(CFStringRef language) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Creates ASCII capable input source list (TIS).
extern CFArrayRef TISCreateASCIICapableInputSourceList(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Selects input source (TIS).
extern OSStatus TISSelectInputSource(TISInputSourceRef inputSource) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Performs the TIS deselect input source operation.
extern OSStatus TISDeselectInputSource(TISInputSourceRef inputSource) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Enables input source (TIS).
extern OSStatus TISEnableInputSource(TISInputSourceRef inputSource) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Disables input source (TIS).
extern OSStatus TISDisableInputSource(TISInputSourceRef inputSource) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS notify selected keyboard input source changed.
extern const CFStringRef kTISNotifySelectedKeyboardInputSourceChanged AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// TIS notify enabled keyboard input sources changed.
extern const CFStringRef kTISNotifyEnabledKeyboardInputSourcesChanged AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Sets input method keyboard layout override (TIS).
extern OSStatus TISSetInputMethodKeyboardLayoutOverride(TISInputSourceRef keyboardLayout) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Copies input method keyboard layout override (TIS).
extern TISInputSourceRef TISCopyInputMethodKeyboardLayoutOverride(void) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

/// Registers input source (TIS).
extern OSStatus TISRegisterInputSource(CFURLRef location) AVAILABLE_MAC_OS_X_VERSION_10_5_AND_LATER;

#ifdef __cplusplus
}
#endif

#endif /* __TEXTINPUTSOURCES__ */
