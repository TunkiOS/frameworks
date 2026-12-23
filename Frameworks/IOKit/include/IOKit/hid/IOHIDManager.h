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
/// The type of a manager.
extern CFTypeID IOHIDManagerGetTypeID(void) API_AVAILABLE(macos(10.5));
/// A manager, which finds input devices.
extern IOHIDManagerRef _Nonnull IOHIDManagerCreate(CFAllocatorRef _Nullable allocator, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Opens all devices the manager has, and those it finds later.
extern IOReturn IOHIDManagerOpen(IOHIDManagerRef _Nonnull manager, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Closes the devices.
extern IOReturn IOHIDManagerClose(IOHIDManagerRef _Nonnull manager, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// A property that the program has set, or null.
extern CFTypeRef _Nullable IOHIDManagerGetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
/// Sets a property of the manager.
extern Boolean IOHIDManagerSetProperty(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull key, CFTypeRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// Has a manager and its devices call the program on a run loop.
extern void IOHIDManagerScheduleWithRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Ends what `IOHIDManagerScheduleWithRunLoop` began.
extern void IOHIDManagerUnscheduleFromRunLoop(IOHIDManagerRef _Nonnull manager, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Has a manager call the program on a queue, once it is activated.
extern void IOHIDManagerSetDispatchQueue(IOHIDManagerRef _Nonnull manager, dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Sets what is called on the queue once a manager is cancelled.
extern void IOHIDManagerSetCancelHandler(IOHIDManagerRef _Nonnull manager, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Starts the calls on the queue.
extern void IOHIDManagerActivate(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Ends the calls on the queue.
extern void IOHIDManagerCancel(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Says which devices the program wants. Null is for all of them.
extern void IOHIDManagerSetDeviceMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
/// Says which devices the program wants, as any of several dictionaries describes them.
extern void IOHIDManagerSetDeviceMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
/// The devices there are of those the program wants, or null for none.
extern CFSetRef _Nullable IOHIDManagerCopyDevices(IOHIDManagerRef _Nonnull manager) API_AVAILABLE(macos(10.5));
/// Calls the program with every device it wants, those already there included.
extern void IOHIDManagerRegisterDeviceMatchingCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Calls the program with every device that goes away.
extern void IOHIDManagerRegisterDeviceRemovalCallback(IOHIDManagerRef _Nonnull manager, IOHIDDeviceCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Calls the program with every report of the devices.
extern void IOHIDManagerRegisterInputReportCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Calls the program with every report of the devices and its time.
void IOHIDManagerRegisterInputReportWithTimeStampCallback(IOHIDManagerRef _Nonnull manager, IOHIDReportWithTimeStampCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Calls the program with every value of the devices that changes.
extern void IOHIDManagerRegisterInputValueCallback(IOHIDManagerRef _Nonnull manager, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Limits the values the program is called with to the elements that a dictionary describes.
extern void IOHIDManagerSetInputValueMatching(IOHIDManagerRef _Nonnull manager, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
/// Limits the values the program is called with to the elements that one of several dictionaries describes.
extern void IOHIDManagerSetInputValueMatchingMultiple(IOHIDManagerRef _Nonnull manager, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
/// Keeps the settings of the devices for later. It has no effect here.
extern void IOHIDManagerSaveToPropertyDomain(IOHIDManagerRef _Nonnull manager, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName, IOOptionBits options) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
