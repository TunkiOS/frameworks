// The Core Foundation type of input sources, and the text input constants.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if !defined(__APPLE__) || TARGET_OS_OSX
#include <HIToolbox/HIToolbox.h>
#include <pthread.h>

// Core Foundation's class registration, which Apple's and the portable Core
// Foundation both export. The SDK has no header for it, so it is named here
// with a pointer to the class record rather than the record's type.
#define HITOOLBOX_SYMBOL2(prefix, name) #prefix #name
#define HITOOLBOX_SYMBOL1(prefix, name) HITOOLBOX_SYMBOL2(prefix, name)
#define HITOOLBOX_SYMBOL(name) HITOOLBOX_SYMBOL1(__USER_LABEL_PREFIX__, name)
extern CFTypeID HIToolboxRegisterClass(const void *runtimeClass) __asm__(HITOOLBOX_SYMBOL(_CFRuntimeRegisterClass));
extern CFTypeRef HIToolboxCreateInstance(CFAllocatorRef allocator, CFTypeID type, CFIndex extraBytes,
                                         unsigned char *category) __asm__(HITOOLBOX_SYMBOL(_CFRuntimeCreateInstance));

// A class with no callbacks: instances compare by identity and hold no
// bytes of their own. The Swift side keeps what each one describes.
// QUIRK: the type's description is "TSMInputSource"; observed with
// CFCopyTypeIDDescription(TISInputSourceGetTypeID()) on macOS 27.0, pinned by
// Tests/TextInputSourcesABI.c.
static const struct {
    CFIndex version;
    const char *name;
    const void *callbacks[10];
} inputSourceClass = { .version = 0, .name = "TSMInputSource" };
static CFTypeID inputSourceType;
static pthread_once_t inputSourceOnce = PTHREAD_ONCE_INIT;

static void registerInputSourceClass(void) {
    inputSourceType = HIToolboxRegisterClass(&inputSourceClass);
}

__attribute__((visibility("hidden")))
CFTypeID HIToolboxInputSourceTypeID(void) {
    pthread_once(&inputSourceOnce, registerInputSourceClass);
    return inputSourceType;
}

__attribute__((visibility("hidden")))
CFTypeRef HIToolboxCreateInputSourceReference(void) {
    return HIToolboxCreateInstance(kCFAllocatorDefault, HIToolboxInputSourceTypeID(), 0, NULL);
}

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
