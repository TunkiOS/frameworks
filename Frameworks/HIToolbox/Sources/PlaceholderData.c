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
// Off Apple platforms the strings are made at load time. They aren't CFSTR's:
// the portable Core Foundation's hold wrong flags on 32-bit big-endian
// processors, where its C functions misread them.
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
    HIToolboxData_kHIDelegateAfterKey = CFStringCreateWithCString(NULL, "HIDelegateAfter", kCFStringEncodingUTF8);
    HIToolboxData_kHIDelegateBeforeKey = CFStringCreateWithCString(NULL, "HIDelegateBefore", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataClassIDKey = CFStringCreateWithCString(NULL, "com.apple.classid", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataDelegateGroupParametersKey = CFStringCreateWithCString(NULL, "com.apple.delegategroupparameters", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataParameterNamesKey = CFStringCreateWithCString(NULL, "com.apple.initparamnames", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataParameterTypesKey = CFStringCreateWithCString(NULL, "com.apple.initparamtypes", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataParameterValuesKey = CFStringCreateWithCString(NULL, "com.apple.initparamvalues", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectCustomDataSuperClassIDKey = CFStringCreateWithCString(NULL, "com.apple.superclassid", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectInitParamDescription = CFStringCreateWithCString(NULL, "description", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectInitParamEventName = CFStringCreateWithCString(NULL, "eventname", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectInitParamEventType = CFStringCreateWithCString(NULL, "type", kCFStringEncodingUTF8);
    HIToolboxData_kHIObjectInitParamUserName = CFStringCreateWithCString(NULL, "username", kCFStringEncodingUTF8);
}
#endif
#endif
