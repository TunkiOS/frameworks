#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <HIToolbox/HIToolbox.h>
#include <pthread.h>

// Core Foundation's runtime class registration ABI is also used by the
// portable Core Foundation implementation. Keep the class record alive for
// the lifetime of the registered type. The input source has no extra bytes;
// its keyboard metadata is owned by the Swift implementation.
extern CFTypeID _CFRuntimeRegisterClass(const void *runtimeClass);
extern CFTypeRef _CFRuntimeCreateInstance(CFAllocatorRef allocator, CFTypeID type,
                                         CFIndex extraBytes, unsigned char *category);
static const struct {
    CFIndex version;
    const char *name;
    const void *callbacks[10];
} inputSourceClass = { .version = 0, .name = "TISInputSource" };
static CFTypeID inputSourceType;
static pthread_once_t inputSourceOnce = PTHREAD_ONCE_INIT;

static void registerInputSourceClass(void) {
    inputSourceType = _CFRuntimeRegisterClass(&inputSourceClass);
}

__attribute__((visibility("hidden")))
CFTypeID HIToolboxInputSourceTypeID(void) {
    pthread_once(&inputSourceOnce, registerInputSourceClass);
    return inputSourceType;
}

__attribute__((visibility("hidden")))
CFTypeRef HIToolboxCreateInputSourceReference(void) {
    return _CFRuntimeCreateInstance(kCFAllocatorDefault, HIToolboxInputSourceTypeID(), 0, NULL);
}

const CFStringRef kTISPropertyInputSourceCategory = CFSTR("TISPropertyInputSourceCategory");
const CFStringRef kTISPropertyInputSourceType = CFSTR("TISPropertyInputSourceType");
const CFStringRef kTISPropertyInputSourceIsASCIICapable = CFSTR("TISPropertyInputSourceIsASCIICapable");
const CFStringRef kTISPropertyInputSourceIsEnableCapable = CFSTR("TISPropertyInputSourceIsEnableCapable");
const CFStringRef kTISPropertyInputSourceIsSelectCapable = CFSTR("TISPropertyInputSourceIsSelectCapable");
const CFStringRef kTISPropertyInputSourceIsEnabled = CFSTR("TISPropertyInputSourceIsEnabled");
const CFStringRef kTISPropertyInputSourceIsSelected = CFSTR("TISPropertyInputSourceIsSelected");
const CFStringRef kTISPropertyInputSourceID = CFSTR("TISPropertyInputSourceID");
const CFStringRef kTISPropertyBundleID = CFSTR("TISPropertyBundleID");
const CFStringRef kTISPropertyInputModeID = CFSTR("TISPropertyInputModeID");
const CFStringRef kTISPropertyLocalizedName = CFSTR("TISPropertyLocalizedName");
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
#endif
