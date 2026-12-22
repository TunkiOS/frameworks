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

__attribute__((constructor)) static void HIToolboxPlaceholderData(void) {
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
}
#endif
#endif
