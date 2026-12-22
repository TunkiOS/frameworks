#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFNetService;
typedef struct __CFNetService *CFNetServiceRef;
struct __CFNetServiceMonitor;
typedef struct __CFNetServiceMonitor *CFNetServiceMonitorRef;
struct __CFNetServiceBrowser;
typedef struct __CFNetServiceBrowser *CFNetServiceBrowserRef;
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainMach API_AVAILABLE(macos(10.2));
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainNetServices API_AVAILABLE(macos(10.2));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetServicesError : int;
typedef enum CFNetServicesError CFNetServicesError;

enum CFNetServicesError : int {
    kCFNetServicesErrorUnknown = -72000L,
    kCFNetServicesErrorCollision = -72001L,
    kCFNetServicesErrorNotFound = -72002L,
    kCFNetServicesErrorInProgress = -72003L,
    kCFNetServicesErrorBadArgument = -72004L,
    kCFNetServicesErrorCancel = -72005L,
    kCFNetServicesErrorInvalid = -72006L,
    kCFNetServicesErrorTimeout = -72007L,
    kCFNetServicesErrorMissingRequiredConfiguration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) = -72008L
};
#else
typedef int CFNetServicesError;

enum {
    kCFNetServicesErrorUnknown = -72000L,
    kCFNetServicesErrorCollision = -72001L,
    kCFNetServicesErrorNotFound = -72002L,
    kCFNetServicesErrorInProgress = -72003L,
    kCFNetServicesErrorBadArgument = -72004L,
    kCFNetServicesErrorCancel = -72005L,
    kCFNetServicesErrorInvalid = -72006L,
    kCFNetServicesErrorTimeout = -72007L,
    kCFNetServicesErrorMissingRequiredConfiguration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) = -72008L
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetServiceMonitorType : int;
typedef enum CFNetServiceMonitorType CFNetServiceMonitorType;

enum CFNetServiceMonitorType : int {
    kCFNetServiceMonitorTXT = 1
};
#else
typedef int CFNetServiceMonitorType;

enum {
    kCFNetServiceMonitorTXT = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFNetServiceRegisterFlags : CFOptionFlags;
typedef enum CFNetServiceRegisterFlags CFNetServiceRegisterFlags;

enum CFNetServiceRegisterFlags : CFOptionFlags {
    kCFNetServiceFlagNoAutoRename = 1
};
#else
typedef CFOptionFlags CFNetServiceRegisterFlags;

enum {
    kCFNetServiceFlagNoAutoRename = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFNetServiceBrowserFlags : CFOptionFlags;
typedef enum CFNetServiceBrowserFlags CFNetServiceBrowserFlags;

enum CFNetServiceBrowserFlags : CFOptionFlags {
    kCFNetServiceFlagMoreComing = 1,
    kCFNetServiceFlagIsDomain = 2,
    kCFNetServiceFlagIsDefault = 4,
    kCFNetServiceFlagIsRegistrationDomain API_DEPRECATED("No longer supported.", macos(10.2, 10.4)) = 4,
    kCFNetServiceFlagRemove = 8
};
#else
typedef CFOptionFlags CFNetServiceBrowserFlags;

enum {
    kCFNetServiceFlagMoreComing = 1,
    kCFNetServiceFlagIsDomain = 2,
    kCFNetServiceFlagIsDefault = 4,
    kCFNetServiceFlagIsRegistrationDomain API_DEPRECATED("No longer supported.", macos(10.2, 10.4)) = 4,
    kCFNetServiceFlagRemove = 8
};
#endif

#pragma pack(push, 2)
struct CFNetServiceClientContext {
    CFIndex version;
    void * _Nullable info;
    CFAllocatorRetainCallBack _Nullable retain;
    CFAllocatorReleaseCallBack _Nullable release;
    CFAllocatorCopyDescriptionCallBack _Nullable copyDescription;
};
#pragma pack(pop)
typedef struct CFNetServiceClientContext CFNetServiceClientContext;
typedef void (*CFNetServiceClientCallBack)(CFNetServiceRef _Nonnull, CFStreamError * _Nullable, void * _Nullable);
typedef void (*CFNetServiceMonitorClientCallBack)(CFNetServiceMonitorRef _Nonnull, CFNetServiceRef _Nullable, CFNetServiceMonitorType, CFDataRef _Nullable, CFStreamError * _Nullable, void * _Nullable);
typedef void (*CFNetServiceBrowserClientCallBack)(CFNetServiceBrowserRef _Nonnull, CFOptionFlags, CFTypeRef _Nullable, CFStreamError * _Nullable, void * _Nullable);
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceMonitorGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceBrowserGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFNetServiceRef _Nonnull CFNetServiceCreate(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStringRef _Nonnull name, SInt32 port) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFNetServiceRef _Nonnull CFNetServiceCreateCopy(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetDomain(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetType(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetName(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceRegisterWithOptions(CFNetServiceRef _Nonnull theService, CFOptionFlags options, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceResolveWithTimeout(CFNetServiceRef _Nonnull theService, CFTimeInterval timeout, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceCancel(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFNetServiceGetTargetHost(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern SInt32 CFNetServiceGetPortNumber(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFNetServiceGetAddressing(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFNetServiceGetTXTData(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceSetTXTData(CFNetServiceRef _Nonnull theService, CFDataRef _Nonnull txtRecord) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFNetServiceCreateDictionaryWithTXTData(CFAllocatorRef _Nullable alloc, CFDataRef _Nonnull txtRecord) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFNetServiceCreateTXTDataWithDictionary(CFAllocatorRef _Nullable alloc, CFDictionaryRef _Nonnull keyValuePairs) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceSetClient(CFNetServiceRef _Nonnull theService, CFNetServiceClientCallBack _Nullable clientCB, CFNetServiceClientContext * _Nullable clientContext) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceScheduleWithRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceUnscheduleFromRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFNetServiceMonitorRef _Nonnull CFNetServiceMonitorCreate(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull theService, CFNetServiceMonitorClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceMonitorInvalidate(CFNetServiceMonitorRef _Nonnull monitor) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceMonitorStart(CFNetServiceMonitorRef _Nonnull monitor, CFNetServiceMonitorType recordType, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceMonitorStop(CFNetServiceMonitorRef _Nonnull monitor, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceMonitorScheduleWithRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceMonitorUnscheduleFromRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFNetServiceBrowserRef _Nonnull CFNetServiceBrowserCreate(CFAllocatorRef _Nullable alloc, CFNetServiceBrowserClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceBrowserInvalidate(CFNetServiceBrowserRef _Nonnull browser) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceBrowserSearchForDomains(CFNetServiceBrowserRef _Nonnull browser, Boolean registrationDomains, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceBrowserSearchForServices(CFNetServiceBrowserRef _Nonnull browser, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceBrowserStopSearch(CFNetServiceBrowserRef _Nonnull browser, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceBrowserScheduleWithRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFNetServiceBrowserUnscheduleFromRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFNetServiceRegister(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 10.4));
__attribute__((visibility("default"))) extern Boolean CFNetServiceResolve(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 10.4));

#ifdef __cplusplus
}
#endif
