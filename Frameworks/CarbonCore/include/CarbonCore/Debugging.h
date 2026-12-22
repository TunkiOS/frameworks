#pragma once
#include <os/availability.h>
#include <sys/cdefs.h>
#include <Availability.h>
#include <TargetConditionals.h>
#include <os/availability.h>

#define kComponentSignatureString "Third Party Client"
#define COMPONENT_SIGNATURE '?*?*'
#define DEBUG_LEVEL_PRODUCTION 0
#define DEBUG_LEVEL_BREAK_ONLY 1
#define DEBUG_LEVEL_EXTERNAL 3
#define DEBUG_LEVEL_INTERNAL 4
#define DEBUGFULL DEBUG_LEVEL_INTERNAL
#define DEBUGLEVEL DEBUG_LEVEL_PRODUCTION
#define DEBUG_NO_OPTIONS 0
#define DEBUG_ASSERT_COMPONENT_NAME_STRING kComponentSignatureString
#define DEBUG_ASSERT_PRODUCTION_CODE (DEBUGLEVEL==0)

#include <AssertMacros.h>

#ifdef __cplusplus
extern "C" {
#endif

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kBlessedBusErrorBait = 1760651505
};
extern void DebugAssert(OSType componentSignature, UInt32 options, const char *assertionString, const char *exceptionLabelString, const char *errorString, const char *fileName, long lineNumber, void *value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    k68kInterruptLevelMask = 7,
    kInVBLTaskMask = 16,
    kInDeferredTaskMask = 32,
    kInSecondaryIntHandlerMask = 64,
    kInNestedInterruptMask = 128
};
extern UInt32 TaskLevel(void) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kComponentDebugOption = 0
};

enum API_DEPRECATED("No longer supported.", macos(10.0, 10.8)) {
    kGetDebugOption = 1,
    kSetDebugOption = 2
};
typedef void (*DebugComponentCallbackProcPtr)(SInt32, UInt32, Boolean *);
typedef DebugComponentCallbackProcPtr DebugComponentCallbackUPP;
extern OSStatus NewDebugComponent(OSType componentSignature, ConstStr255Param componentName, DebugComponentCallbackUPP componentCallback) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus NewDebugOption(OSType componentSignature, SInt32 optionSelectorNum, ConstStr255Param optionName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus DisposeDebugComponent(OSType componentSignature) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus GetDebugComponentInfo(UInt32 itemIndex, OSType *componentSignature, Str255 componentName) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus GetDebugOptionInfo(UInt32 itemIndex, OSType componentSignature, SInt32 *optionSelectorNum, Str255 optionName, Boolean *optionSetting) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern OSStatus SetDebugOptionValue(OSType componentSignature, SInt32 optionSelectorNum, Boolean newOptionSetting) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
typedef void (*DebugAssertOutputHandlerProcPtr)(OSType, UInt32, const char *, const char *, const char *, const char *, long, void *, ConstStr255Param);
typedef DebugAssertOutputHandlerProcPtr DebugAssertOutputHandlerUPP;
extern void InstallDebugAssertOutputHandler(DebugAssertOutputHandlerUPP handler) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern const char *GetMacOSStatusErrorString(OSStatus err) API_AVAILABLE(macos(10.4), macCatalyst(11.0), ios(27.0)) API_UNAVAILABLE(tvos, watchos);
extern const char *GetMacOSStatusCommentString(OSStatus err) API_AVAILABLE(macos(10.4), macCatalyst(11.0), ios(27.0)) API_UNAVAILABLE(tvos, watchos);
extern DebugComponentCallbackUPP NewDebugComponentCallbackUPP(DebugComponentCallbackProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern DebugAssertOutputHandlerUPP NewDebugAssertOutputHandlerUPP(DebugAssertOutputHandlerProcPtr userRoutine) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeDebugComponentCallbackUPP(DebugComponentCallbackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void DisposeDebugAssertOutputHandlerUPP(DebugAssertOutputHandlerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeDebugComponentCallbackUPP(SInt32 optionSelectorNum, UInt32 command, Boolean *optionSetting, DebugComponentCallbackUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void InvokeDebugAssertOutputHandlerUPP(OSType componentSignature, UInt32 options, const char *assertionString, const char *exceptionLabelString, const char *errorString, const char *fileName, long lineNumber, void *value, ConstStr255Param outputMsg, DebugAssertOutputHandlerUPP userUPP) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
