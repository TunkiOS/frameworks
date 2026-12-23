#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFNetService;
/// A Bonjour service that is published or was found.
typedef struct __CFNetService *CFNetServiceRef;
struct __CFNetServiceMonitor;
/// Tells of the changes of a service's TXT record.
typedef struct __CFNetServiceMonitor *CFNetServiceMonitorRef;
struct __CFNetServiceBrowser;
/// Searches for services or domains.
typedef struct __CFNetServiceBrowser *CFNetServiceBrowserRef;
/// The domain of errors that are numbers of Mach.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainMach API_AVAILABLE(macos(10.2));
/// The domain of errors of CFNetServicesError.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainNetServices API_AVAILABLE(macos(10.2));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetServicesError : int;
/// The errors in the domain kCFStreamErrorDomainNetServices.
typedef enum CFNetServicesError CFNetServicesError;

enum CFNetServicesError : int {
    /// Something failed that has no number of its own.
    kCFNetServicesErrorUnknown = -72000L,
    /// Another service has the name.
    kCFNetServicesErrorCollision = -72001L,
    /// There is no such service.
    kCFNetServicesErrorNotFound = -72002L,
    /// The object is busy with an earlier request.
    kCFNetServicesErrorInProgress = -72003L,
    /// A value wasn't allowed.
    kCFNetServicesErrorBadArgument = -72004L,
    /// The work was cancelled.
    kCFNetServicesErrorCancel = -72005L,
    /// The object can't be used any more.
    kCFNetServicesErrorInvalid = -72006L,
    /// The time was over.
    kCFNetServicesErrorTimeout = -72007L,
    /// The program doesn't declare which services it searches for.
    kCFNetServicesErrorMissingRequiredConfiguration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) = -72008L
};
#else
typedef int CFNetServicesError;

enum {
    /// Something failed that has no number of its own.
    kCFNetServicesErrorUnknown = -72000L,
    /// Another service has the name.
    kCFNetServicesErrorCollision = -72001L,
    /// There is no such service.
    kCFNetServicesErrorNotFound = -72002L,
    /// The object is busy with an earlier request.
    kCFNetServicesErrorInProgress = -72003L,
    /// A value wasn't allowed.
    kCFNetServicesErrorBadArgument = -72004L,
    /// The work was cancelled.
    kCFNetServicesErrorCancel = -72005L,
    /// The object can't be used any more.
    kCFNetServicesErrorInvalid = -72006L,
    /// The time was over.
    kCFNetServicesErrorTimeout = -72007L,
    /// The program doesn't declare which services it searches for.
    kCFNetServicesErrorMissingRequiredConfiguration API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) API_UNAVAILABLE(watchos) = -72008L
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFNetServiceMonitorType : int;
/// What a monitor watches.
typedef enum CFNetServiceMonitorType CFNetServiceMonitorType;

enum CFNetServiceMonitorType : int {
    /// The TXT record.
    kCFNetServiceMonitorTXT = 1
};
#else
typedef int CFNetServiceMonitorType;

enum {
    /// The TXT record.
    kCFNetServiceMonitorTXT = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFNetServiceRegisterFlags : CFOptionFlags;
/// How a service is published.
typedef enum CFNetServiceRegisterFlags CFNetServiceRegisterFlags;

enum CFNetServiceRegisterFlags : CFOptionFlags {
    /// Fail when the name is taken, instead of changing it.
    kCFNetServiceFlagNoAutoRename = 1
};
#else
typedef CFOptionFlags CFNetServiceRegisterFlags;

enum {
    /// Fail when the name is taken, instead of changing it.
    kCFNetServiceFlagNoAutoRename = 1
};
#endif
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CFNetServiceBrowserFlags : CFOptionFlags;
/// What a browser found.
typedef enum CFNetServiceBrowserFlags CFNetServiceBrowserFlags;

enum CFNetServiceBrowserFlags : CFOptionFlags {
    /// There is more to follow at once.
    kCFNetServiceFlagMoreComing = 1,
    /// It is a domain, and not a service.
    kCFNetServiceFlagIsDomain = 2,
    /// It is the domain that is used when none is given.
    kCFNetServiceFlagIsDefault = 4,
    /// An older name of kCFNetServiceFlagIsDefault.
    kCFNetServiceFlagIsRegistrationDomain API_DEPRECATED("No longer supported.", macos(10.2, 10.4)) = 4,
    /// It has gone away.
    kCFNetServiceFlagRemove = 8
};
#else
typedef CFOptionFlags CFNetServiceBrowserFlags;

enum {
    /// There is more to follow at once.
    kCFNetServiceFlagMoreComing = 1,
    /// It is a domain, and not a service.
    kCFNetServiceFlagIsDomain = 2,
    /// It is the domain that is used when none is given.
    kCFNetServiceFlagIsDefault = 4,
    /// An older name of kCFNetServiceFlagIsDefault.
    kCFNetServiceFlagIsRegistrationDomain API_DEPRECATED("No longer supported.", macos(10.2, 10.4)) = 4,
    /// It has gone away.
    kCFNetServiceFlagRemove = 8
};
#endif

#pragma pack(push, 2)
/// What the callback of a service, browser or monitor gets, and how it is kept.
struct CFNetServiceClientContext {
    CFIndex version;
    void * _Nullable info;
    CFAllocatorRetainCallBack _Nullable retain;
    CFAllocatorReleaseCallBack _Nullable release;
    CFAllocatorCopyDescriptionCallBack _Nullable copyDescription;
};
#pragma pack(pop)
typedef struct CFNetServiceClientContext CFNetServiceClientContext;
/// Called when a service was published or resolved, or when that failed or ended.
typedef void (*CFNetServiceClientCallBack)(CFNetServiceRef _Nonnull, CFStreamError * _Nullable, void * _Nullable);
/// Called with a new record, or when a monitor stopped.
typedef void (*CFNetServiceMonitorClientCallBack)(CFNetServiceMonitorRef _Nonnull, CFNetServiceRef _Nullable, CFNetServiceMonitorType, CFDataRef _Nullable, CFStreamError * _Nullable, void * _Nullable);
/// Called for everything that is found or goes away, and with an error or at the end, when there is no object.
typedef void (*CFNetServiceBrowserClientCallBack)(CFNetServiceBrowserRef _Nonnull, CFOptionFlags, CFTypeRef _Nullable, CFStreamError * _Nullable, void * _Nullable);
/// The type of CFNetServiceRef.
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The type of CFNetServiceMonitorRef.
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceMonitorGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The type of CFNetServiceBrowserRef.
__attribute__((visibility("default"))) extern CFTypeID CFNetServiceBrowserGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a service, to publish it at a port or to resolve it. An empty domain stands for the usual one.
__attribute__((visibility("default"))) extern CFNetServiceRef _Nonnull CFNetServiceCreate(CFAllocatorRef _Nullable alloc, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStringRef _Nonnull name, SInt32 port) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a service like another one. It has no client.
__attribute__((visibility("default"))) extern CFNetServiceRef _Nonnull CFNetServiceCreateCopy(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull service) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The domain, such as `local.`.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetDomain(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The type, such as `_http._tcp`.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetType(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The name, which publishing may have changed.
__attribute__((visibility("default"))) extern CFStringRef _Nonnull CFNetServiceGetName(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Publishes a service. Without a client it returns when the service is cancelled from another thread.
__attribute__((visibility("default"))) extern Boolean CFNetServiceRegisterWithOptions(CFNetServiceRef _Nonnull theService, CFOptionFlags options, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Looks for the host, port, addresses and TXT record of a service. Without a client it waits for them. A timeout of 0 stands for none.
__attribute__((visibility("default"))) extern Boolean CFNetServiceResolveWithTimeout(CFNetServiceRef _Nonnull theService, CFTimeInterval timeout, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops publishing or resolving. The client is told, with kCFNetServicesErrorCancel.
__attribute__((visibility("default"))) extern void CFNetServiceCancel(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The host of a service that was resolved, or NULL.
__attribute__((visibility("default"))) extern CFStringRef _Nullable CFNetServiceGetTargetHost(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The port, or -1 for a service that was found but not resolved.
__attribute__((visibility("default"))) extern SInt32 CFNetServiceGetPortNumber(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.5, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The addresses of a service that was resolved, `sockaddr` values in CFDataRefs, or NULL.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFNetServiceGetAddressing(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The TXT record, or NULL.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFNetServiceGetTXTData(CFNetServiceRef _Nonnull theService) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Sets the TXT record, also of a service that is published already.
__attribute__((visibility("default"))) extern Boolean CFNetServiceSetTXTData(CFNetServiceRef _Nonnull theService, CFDataRef _Nonnull txtRecord) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The entries of a TXT record: their data by their names, or null for a name without a value.
__attribute__((visibility("default"))) extern CFDictionaryRef _Nullable CFNetServiceCreateDictionaryWithTXTData(CFAllocatorRef _Nullable alloc, CFDataRef _Nonnull txtRecord) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a TXT record of entries, whose values are data or strings.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFNetServiceCreateTXTDataWithDictionary(CFAllocatorRef _Nullable alloc, CFDictionaryRef _Nonnull keyValuePairs) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Sets who is called, or nobody for NULL.
__attribute__((visibility("default"))) extern Boolean CFNetServiceSetClient(CFNetServiceRef _Nonnull theService, CFNetServiceClientCallBack _Nullable clientCB, CFNetServiceClientContext * _Nullable clientContext) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceScheduleWithRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// No longer has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceUnscheduleFromRunLoop(CFNetServiceRef _Nonnull theService, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a monitor of a service, which waits to be started.
__attribute__((visibility("default"))) extern CFNetServiceMonitorRef _Nonnull CFNetServiceMonitorCreate(CFAllocatorRef _Nullable alloc, CFNetServiceRef _Nonnull theService, CFNetServiceMonitorClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops a monitor for good.
__attribute__((visibility("default"))) extern void CFNetServiceMonitorInvalidate(CFNetServiceMonitorRef _Nonnull monitor) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Begins to watch.
__attribute__((visibility("default"))) extern Boolean CFNetServiceMonitorStart(CFNetServiceMonitorRef _Nonnull monitor, CFNetServiceMonitorType recordType, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops watching. The client is told, with the given error.
__attribute__((visibility("default"))) extern void CFNetServiceMonitorStop(CFNetServiceMonitorRef _Nonnull monitor, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceMonitorScheduleWithRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// No longer has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceMonitorUnscheduleFromRunLoop(CFNetServiceMonitorRef _Nonnull monitor, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.4, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a browser, which waits to be given something to search for.
__attribute__((visibility("default"))) extern CFNetServiceBrowserRef _Nonnull CFNetServiceBrowserCreate(CFAllocatorRef _Nullable alloc, CFNetServiceBrowserClientCallBack _Nonnull clientCB, CFNetServiceClientContext * _Nonnull clientContext) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops a browser for good.
__attribute__((visibility("default"))) extern void CFNetServiceBrowserInvalidate(CFNetServiceBrowserRef _Nonnull browser) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Searches for the domains in which services can be found, or published.
__attribute__((visibility("default"))) extern Boolean CFNetServiceBrowserSearchForDomains(CFNetServiceBrowserRef _Nonnull browser, Boolean registrationDomains, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Searches for the services of a type in a domain.
__attribute__((visibility("default"))) extern Boolean CFNetServiceBrowserSearchForServices(CFNetServiceBrowserRef _Nonnull browser, CFStringRef _Nonnull domain, CFStringRef _Nonnull serviceType, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops searching. The client is told, with the given error.
__attribute__((visibility("default"))) extern void CFNetServiceBrowserStopSearch(CFNetServiceBrowserRef _Nonnull browser, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceBrowserScheduleWithRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// No longer has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFNetServiceBrowserUnscheduleFromRunLoop(CFNetServiceBrowserRef _Nonnull browser, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.2, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Publishes a service without options.
__attribute__((visibility("default"))) extern Boolean CFNetServiceRegister(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 10.4));
/// Resolves a service, however long it takes.
__attribute__((visibility("default"))) extern Boolean CFNetServiceResolve(CFNetServiceRef _Nonnull theService, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.2, 10.4));

#ifdef __cplusplus
}
#endif
