#pragma once
#include <os/availability.h>
#include <IOKit/IOTypes.h>
#include <IOKit/IOReturn.h>
#include <IOKit/hid/IOHIDLib.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOHIDManagerOptions : uint32_t;
typedef enum IOHIDManagerOptions IOHIDManagerOptions;

enum IOHIDManagerOptions : uint32_t {
    kIOHIDManagerOptionNone = 0,
    kIOHIDManagerOptionUsePersistentProperties = 1,
    kIOHIDManagerOptionDoNotLoadProperties = 2,
    kIOHIDManagerOptionDoNotSaveProperties = 4,
    kIOHIDManagerOptionIndependentDevices = 8
};
#else
typedef uint32_t IOHIDManagerOptions;

enum {
    kIOHIDManagerOptionNone = 0,
    kIOHIDManagerOptionUsePersistentProperties = 1,
    kIOHIDManagerOptionDoNotLoadProperties = 2,
    kIOHIDManagerOptionDoNotSaveProperties = 4,
    kIOHIDManagerOptionIndependentDevices = 8
};
#endif
struct __attribute__((objc_bridge(id))) __IOHIDManager;
typedef struct __IOHIDManager *IOHIDManagerRef;
extern CFTypeID IOHIDManagerGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDManagerRef _Nonnull IOHIDManagerCreate(CFAllocatorRef _Nullable allocator, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDManagerOpen(IOHIDManagerRef _Nonnull manager, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDManagerClose(IOHIDManagerRef _Nonnull manager, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern CFTypeRef _Nullable IOHIDManagerGetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDManagerSetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerScheduleWithRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerUnscheduleFromRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerSetDispatchQueue(IOHIDManagerRef _Nonnull manager, dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDManagerSetCancelHandler(IOHIDManagerRef _Nonnull manager, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDManagerActivate(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDManagerCancel(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDManagerSetDeviceMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerSetDeviceMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
extern CFSetRef _Nullable IOHIDManagerCopyDevices(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerRegisterDeviceMatchingCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerRegisterDeviceRemovalCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerRegisterInputReportCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
void IOHIDManagerRegisterInputReportWithTimeStampCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportWithTimeStampCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDManagerRegisterInputValueCallback(IOHIDManagerRef _Nonnull manager, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerSetInputValueMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerSetInputValueMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
extern void IOHIDManagerSaveToPropertyDomain(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName, IOOptionBits options) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
