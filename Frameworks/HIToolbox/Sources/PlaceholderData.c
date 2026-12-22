// Exported data of HIToolbox, with the values the installed library holds.
// Written by Scripts/hitoolbox-placeholders.py: do not edit.
#if defined(__APPLE__)
#include <TargetConditionals.h>
#endif
#if !defined(__APPLE__) || TARGET_OS_OSX
#include <HIToolbox/HIToolbox.h>

const float kHIToolboxVersionNumber = 1272.0f;
const HIViewID kHIViewMenuContentID = { 'menu', 0 };
const HIViewID kHIViewWindowContentID = { 'wind', 1 };
const HIViewID kHIViewWindowGrowBoxID = { 'wind', 7 };

#if defined(__APPLE__)
CFStringRef IMKTextOrientationName = CFSTR("IMKTextOrientation");
const CFStringRef kHIDelegateAfterKey = CFSTR("HIDelegateAfter");
const CFStringRef kHIDelegateBeforeKey = CFSTR("HIDelegateBefore");
const CFStringRef kHIObjectCustomDataClassIDKey = CFSTR("com.apple.classid");
const CFStringRef kHIObjectCustomDataDelegateGroupParametersKey = CFSTR("com.apple.delegategroupparameters");
const CFStringRef kHIObjectCustomDataParameterNamesKey = CFSTR("com.apple.initparamnames");
const CFStringRef kHIObjectCustomDataParameterTypesKey = CFSTR("com.apple.initparamtypes");
const CFStringRef kHIObjectCustomDataParameterValuesKey = CFSTR("com.apple.initparamvalues");
const CFStringRef kHIObjectCustomDataSuperClassIDKey = CFSTR("com.apple.superclassid");
const CFStringRef kHIObjectInitParamDescription = CFSTR("description");
const CFStringRef kHIObjectInitParamEventName = CFSTR("eventname");
const CFStringRef kHIObjectInitParamEventType = CFSTR("type");
const CFStringRef kHIObjectInitParamUserName = CFSTR("username");
#else
// Core Foundation's constant strings are made at load time off Apple platforms.
CFStringRef HIToolboxData_IMKTextOrientationName __asm__("IMKTextOrientationName");
CFStringRef HIToolboxData_kHIDelegateAfterKey __asm__("kHIDelegateAfterKey");
CFStringRef HIToolboxData_kHIDelegateBeforeKey __asm__("kHIDelegateBeforeKey");
CFStringRef HIToolboxData_kHIObjectCustomDataClassIDKey __asm__("kHIObjectCustomDataClassIDKey");
CFStringRef HIToolboxData_kHIObjectCustomDataDelegateGroupParametersKey __asm__("kHIObjectCustomDataDelegateGroupParametersKey");
CFStringRef HIToolboxData_kHIObjectCustomDataParameterNamesKey __asm__("kHIObjectCustomDataParameterNamesKey");
CFStringRef HIToolboxData_kHIObjectCustomDataParameterTypesKey __asm__("kHIObjectCustomDataParameterTypesKey");
CFStringRef HIToolboxData_kHIObjectCustomDataParameterValuesKey __asm__("kHIObjectCustomDataParameterValuesKey");
CFStringRef HIToolboxData_kHIObjectCustomDataSuperClassIDKey __asm__("kHIObjectCustomDataSuperClassIDKey");
CFStringRef HIToolboxData_kHIObjectInitParamDescription __asm__("kHIObjectInitParamDescription");
CFStringRef HIToolboxData_kHIObjectInitParamEventName __asm__("kHIObjectInitParamEventName");
CFStringRef HIToolboxData_kHIObjectInitParamEventType __asm__("kHIObjectInitParamEventType");
CFStringRef HIToolboxData_kHIObjectInitParamUserName __asm__("kHIObjectInitParamUserName");
CFStringRef HIToolboxData_kTISCategoryInkInputSource __asm__("kTISCategoryInkInputSource");
CFStringRef HIToolboxData_kTISCategoryKeyboardInputSource __asm__("kTISCategoryKeyboardInputSource");
CFStringRef HIToolboxData_kTISCategoryPaletteInputSource __asm__("kTISCategoryPaletteInputSource");
CFStringRef HIToolboxData_kTISNotifyEnabledKeyboardInputSourcesChanged __asm__("kTISNotifyEnabledKeyboardInputSourcesChanged");
CFStringRef HIToolboxData_kTISNotifySelectedKeyboardInputSourceChanged __asm__("kTISNotifySelectedKeyboardInputSourceChanged");
CFStringRef HIToolboxData_kTISPropertyBundleID __asm__("kTISPropertyBundleID");
CFStringRef HIToolboxData_kTISPropertyIconImageURL __asm__("kTISPropertyIconImageURL");
CFStringRef HIToolboxData_kTISPropertyIconRef __asm__("kTISPropertyIconRef");
CFStringRef HIToolboxData_kTISPropertyInputModeID __asm__("kTISPropertyInputModeID");
CFStringRef HIToolboxData_kTISPropertyInputSourceCategory __asm__("kTISPropertyInputSourceCategory");
CFStringRef HIToolboxData_kTISPropertyInputSourceID __asm__("kTISPropertyInputSourceID");
CFStringRef HIToolboxData_kTISPropertyInputSourceIsASCIICapable __asm__("kTISPropertyInputSourceIsASCIICapable");
CFStringRef HIToolboxData_kTISPropertyInputSourceIsEnableCapable __asm__("kTISPropertyInputSourceIsEnableCapable");
CFStringRef HIToolboxData_kTISPropertyInputSourceIsEnabled __asm__("kTISPropertyInputSourceIsEnabled");
CFStringRef HIToolboxData_kTISPropertyInputSourceIsSelectCapable __asm__("kTISPropertyInputSourceIsSelectCapable");
CFStringRef HIToolboxData_kTISPropertyInputSourceIsSelected __asm__("kTISPropertyInputSourceIsSelected");
CFStringRef HIToolboxData_kTISPropertyInputSourceLanguages __asm__("kTISPropertyInputSourceLanguages");
CFStringRef HIToolboxData_kTISPropertyInputSourceType __asm__("kTISPropertyInputSourceType");
CFStringRef HIToolboxData_kTISPropertyLocalizedName __asm__("kTISPropertyLocalizedName");
CFStringRef HIToolboxData_kTISPropertyUnicodeKeyLayoutData __asm__("kTISPropertyUnicodeKeyLayoutData");
CFStringRef HIToolboxData_kTISTypeCharacterPalette __asm__("kTISTypeCharacterPalette");
CFStringRef HIToolboxData_kTISTypeInk __asm__("kTISTypeInk");
CFStringRef HIToolboxData_kTISTypeKeyboardInputMethodModeEnabled __asm__("kTISTypeKeyboardInputMethodModeEnabled");
CFStringRef HIToolboxData_kTISTypeKeyboardInputMethodWithoutModes __asm__("kTISTypeKeyboardInputMethodWithoutModes");
CFStringRef HIToolboxData_kTISTypeKeyboardInputMode __asm__("kTISTypeKeyboardInputMode");
CFStringRef HIToolboxData_kTISTypeKeyboardLayout __asm__("kTISTypeKeyboardLayout");
CFStringRef HIToolboxData_kTISTypeKeyboardViewer __asm__("kTISTypeKeyboardViewer");

__attribute__((constructor)) static void HIToolboxPlaceholderData(void) {
    HIToolboxData_IMKTextOrientationName = CFSTR("IMKTextOrientation");
    HIToolboxData_kHIDelegateAfterKey = CFSTR("HIDelegateAfter");
    HIToolboxData_kHIDelegateBeforeKey = CFSTR("HIDelegateBefore");
    HIToolboxData_kHIObjectCustomDataClassIDKey = CFSTR("com.apple.classid");
    HIToolboxData_kHIObjectCustomDataDelegateGroupParametersKey = CFSTR("com.apple.delegategroupparameters");
    HIToolboxData_kHIObjectCustomDataParameterNamesKey = CFSTR("com.apple.initparamnames");
    HIToolboxData_kHIObjectCustomDataParameterTypesKey = CFSTR("com.apple.initparamtypes");
    HIToolboxData_kHIObjectCustomDataParameterValuesKey = CFSTR("com.apple.initparamvalues");
    HIToolboxData_kHIObjectCustomDataSuperClassIDKey = CFSTR("com.apple.superclassid");
    HIToolboxData_kHIObjectInitParamDescription = CFSTR("description");
    HIToolboxData_kHIObjectInitParamEventName = CFSTR("eventname");
    HIToolboxData_kHIObjectInitParamEventType = CFSTR("type");
    HIToolboxData_kHIObjectInitParamUserName = CFSTR("username");
    HIToolboxData_kTISCategoryInkInputSource = CFSTR("TISCategoryInkInputSource");
    HIToolboxData_kTISCategoryKeyboardInputSource = CFSTR("TISCategoryKeyboardInputSource");
    HIToolboxData_kTISCategoryPaletteInputSource = CFSTR("TISCategoryPaletteInputSource");
    HIToolboxData_kTISNotifyEnabledKeyboardInputSourcesChanged = CFSTR("com.apple.Carbon.TISNotifyEnabledKeyboardInputSourcesChanged");
    HIToolboxData_kTISNotifySelectedKeyboardInputSourceChanged = CFSTR("com.apple.Carbon.TISNotifySelectedKeyboardInputSourceChanged");
    HIToolboxData_kTISPropertyBundleID = CFSTR("TSMInputSourcePropertyBundleID");
    HIToolboxData_kTISPropertyIconImageURL = CFSTR("TISPropertyIconImageURL");
    HIToolboxData_kTISPropertyIconRef = CFSTR("TISPropertyIconRef");
    HIToolboxData_kTISPropertyInputModeID = CFSTR("TSMInputSourcePropertyInputMode");
    HIToolboxData_kTISPropertyInputSourceCategory = CFSTR("TISPropertyInputSourceCategory");
    HIToolboxData_kTISPropertyInputSourceID = CFSTR("TISPropertyInputSourceID");
    HIToolboxData_kTISPropertyInputSourceIsASCIICapable = CFSTR("TISPropertyInputSourceIsASCIICapable");
    HIToolboxData_kTISPropertyInputSourceIsEnableCapable = CFSTR("TISPropertyInputSourceIsEnableCapable");
    HIToolboxData_kTISPropertyInputSourceIsEnabled = CFSTR("TSMInputSourcePropertyIsEnabled");
    HIToolboxData_kTISPropertyInputSourceIsSelectCapable = CFSTR("TISPropertyInputSourceIsSelectCapable");
    HIToolboxData_kTISPropertyInputSourceIsSelected = CFSTR("TSMInputSourcePropertyIsSelected");
    HIToolboxData_kTISPropertyInputSourceLanguages = CFSTR("TISPropertyInputSourceLanguages");
    HIToolboxData_kTISPropertyInputSourceType = CFSTR("TISPropertyInputSourceType");
    HIToolboxData_kTISPropertyLocalizedName = CFSTR("TSMInputSourcePropertyLocalizedName");
    HIToolboxData_kTISPropertyUnicodeKeyLayoutData = CFSTR("TISPropertyUnicodeKeyLayoutData");
    HIToolboxData_kTISTypeCharacterPalette = CFSTR("TISTypeCharacterPalette");
    HIToolboxData_kTISTypeInk = CFSTR("TISTypeInk");
    HIToolboxData_kTISTypeKeyboardInputMethodModeEnabled = CFSTR("TISTypeKeyboardInputMethodModeEnabled");
    HIToolboxData_kTISTypeKeyboardInputMethodWithoutModes = CFSTR("TISTypeKeyboardInputMethodWithoutModes");
    HIToolboxData_kTISTypeKeyboardInputMode = CFSTR("TISTypeKeyboardInputMode");
    HIToolboxData_kTISTypeKeyboardLayout = CFSTR("TISTypeKeyboardLayout");
    HIToolboxData_kTISTypeKeyboardViewer = CFSTR("TISTypeKeyboardViewer");
}
#endif
#endif
