#pragma once
#include <os/availability.h>
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    keyDirectObject = '----',
    keyErrorNumber = 'errn',
    keyErrorString = 'errs',
    keyProcessSerialNumber = 'psn ',
    keyPreDispatch = 'phac',
    keySelectProc = 'selh',
    keyAERecorderCount = 'recr',
    keyAEVersion = 'vers'
};
#else

enum {
    keyDirectObject = '----',
    keyErrorNumber = 'errn',
    keyErrorString = 'errs',
    keyProcessSerialNumber = 'psn ',
    keyPreDispatch = 'phac',
    keySelectProc = 'selh',
    keyAERecorderCount = 'recr',
    keyAEVersion = 'vers'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEKeyword {
    kAEApplicationActivationExpected = 'aapd'
};
#else

enum {
    kAEApplicationActivationExpected = 'aapd'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    kCoreEventClass = 'aevt'
};
#else

enum {
    kCoreEventClass = 'aevt'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEEventID {
    kAEOpenApplication = 'oapp',
    kAEOpenDocuments = 'odoc',
    kAEPrintDocuments = 'pdoc',
    kAEOpenContents = 'ocon',
    kAEQuitApplication = 'quit',
    kAEAnswer = 'ansr',
    kAEApplicationDied = 'obit',
    kAEShowPreferences = 'pref'
};
#else

enum {
    kAEOpenApplication = 'oapp',
    kAEOpenDocuments = 'odoc',
    kAEPrintDocuments = 'pdoc',
    kAEOpenContents = 'ocon',
    kAEQuitApplication = 'quit',
    kAEAnswer = 'ansr',
    kAEApplicationDied = 'obit',
    kAEShowPreferences = 'pref'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : DescType {
    keyAERestoreAppState = 'rsto'
};
#else

enum {
    keyAERestoreAppState = 'rsto'
};
#endif
#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) : AEEventID {
    kAEStartRecording = 'reca',
    kAEStopRecording = 'recc',
    kAENotifyStartRecording = 'rec1',
    kAENotifyStopRecording = 'rec0',
    kAENotifyRecording = 'recr'
};
#else

enum {
    kAEStartRecording = 'reca',
    kAEStopRecording = 'recc',
    kAENotifyStartRecording = 'rec1',
    kAENotifyStopRecording = 'rec0',
    kAENotifyRecording = 'recr'
};
#endif
typedef SInt8 AEEventSource;

enum {
    kAEUnknownSource = 0,
    kAEDirectCall = 1,
    kAESameProcess = 2,
    kAELocalProcess = 3,
    kAERemoteProcess = 4
};

enum {
    errAETargetAddressNotPermitted = -1742,
    errAEEventNotPermitted = -1743
};
extern OSErr AEInstallEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP handler, SRefCon handlerRefcon, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AERemoveEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP handler, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetEventHandler(AEEventClass theAEEventClass, AEEventID theAEEventID, AEEventHandlerUPP *handler, SRefCon *handlerRefcon, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEInstallSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP handler, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AERemoveSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP handler, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEGetSpecialHandler(AEKeyword functionClass, AEEventHandlerUPP *handler, Boolean isSysHandler) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSErr AEManagerInfo(AEKeyword keyWord, long *result) API_AVAILABLE(macos(10.0)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kAERemoteProcessURLKey API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kAERemoteProcessNameKey API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kAERemoteProcessUserIDKey API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kAERemoteProcessProcessIDKey API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);

#pragma pack(push, 2)
struct AERemoteProcessResolverContext {
    CFIndex version;
    void *info;
    CFAllocatorRetainCallBack retain;
    CFAllocatorReleaseCallBack release;
    CFAllocatorCopyDescriptionCallBack copyDescription;
};
#pragma pack(pop)
typedef struct AERemoteProcessResolverContext AERemoteProcessResolverContext;
struct AERemoteProcessResolver;
typedef struct AERemoteProcessResolver *AERemoteProcessResolverRef;
extern AERemoteProcessResolverRef AECreateRemoteProcessResolver(CFAllocatorRef allocator, CFURLRef url) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern void AEDisposeRemoteProcessResolver(AERemoteProcessResolverRef ref) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern CFArrayRef AERemoteProcessResolverGetProcesses(AERemoteProcessResolverRef ref, CFStreamError *outError) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
typedef void (*AERemoteProcessResolverCallback)(AERemoteProcessResolverRef, void *);
extern void AERemoteProcessResolverScheduleWithRunLoop(AERemoteProcessResolverRef ref, CFRunLoopRef runLoop, CFStringRef runLoopMode, AERemoteProcessResolverCallback callback, const AERemoteProcessResolverContext *ctx) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
extern OSStatus AEDeterminePermissionToAutomateTarget(const AEAddressDesc *target, AEEventClass theAEEventClass, AEEventID theAEEventID, Boolean askUserIfNeeded) API_AVAILABLE(macos(10.14)) API_UNAVAILABLE(ios, tvos, watchos);

enum {
    errAEEventWouldRequireUserConsent API_AVAILABLE(macos(10.14)) = -1744
};

enum {
    kAEDoNotPromptForUserConsent API_AVAILABLE(macos(10.14)) = 131072
};

#ifdef __cplusplus
}
#endif
