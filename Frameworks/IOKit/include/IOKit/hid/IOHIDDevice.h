#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The type of an input device.
extern CFTypeID IOHIDDeviceGetTypeID(void) API_AVAILABLE(macos(10.5));
/// An object for the input device behind a service, or null if the service is none.
extern IOHIDDeviceRef _Nullable IOHIDDeviceCreate(CFAllocatorRef _Nullable allocator, io_service_t service) API_AVAILABLE(macos(10.5));
/// The service of a device, which the caller doesn't release.
extern io_service_t IOHIDDeviceGetService(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.6));
/// Opens a device, which its values and reports need.
extern IOReturn IOHIDDeviceOpen(IOHIDDeviceRef _Nonnull device, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Closes a device.
extern IOReturn IOHIDDeviceClose(IOHIDDeviceRef _Nonnull device, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Whether a device has a usage, be it its primary one or another.
extern Boolean IOHIDDeviceConformsTo(IOHIDDeviceRef _Nonnull device, uint32_t usagePage, uint32_t usage) API_AVAILABLE(macos(10.5));
/// A property of a device, or null. The device keeps it.
extern CFTypeRef _Nullable IOHIDDeviceGetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
/// Sets a property for this object alone.
extern Boolean IOHIDDeviceSetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) API_AVAILABLE(macos(10.5));
/// The elements that a dictionary describes, or all of them for null. If there are none the result is null.
extern CFArrayRef _Nullable IOHIDDeviceCopyMatchingElements(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Has a device call the program on a run loop.
extern void IOHIDDeviceScheduleWithRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Ends what `IOHIDDeviceScheduleWithRunLoop` began.
extern void IOHIDDeviceUnscheduleFromRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Has a device call the program on a queue, once it is activated.
extern void IOHIDDeviceSetDispatchQueue(IOHIDDeviceRef _Nonnull device, dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Sets what is called on the queue once a device is cancelled.
extern void IOHIDDeviceSetCancelHandler(IOHIDDeviceRef _Nonnull device, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Starts the calls on the queue.
extern void IOHIDDeviceActivate(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Ends the calls on the queue.
extern void IOHIDDeviceCancel(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Calls the program when a device goes away.
extern void IOHIDDeviceRegisterRemovalCallback(IOHIDDeviceRef _Nonnull device, IOHIDCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Calls the program with every value of an open device that changes.
extern void IOHIDDeviceRegisterInputValueCallback(IOHIDDeviceRef _Nonnull device, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Copies every report of an open device into a buffer, and calls the program.
extern void IOHIDDeviceRegisterInputReportCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Does as `IOHIDDeviceRegisterInputReportCallback`, and gives the time as well.
extern void IOHIDDeviceRegisterInputReportWithTimeStampCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportWithTimeStampCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.10));
/// Limits the values the program is called with to the elements that a dictionary describes.
extern void IOHIDDeviceSetInputValueMatching(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
/// Limits the values the program is called with to the elements that one of several dictionaries describes.
extern void IOHIDDeviceSetInputValueMatchingMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
/// Sends an element a value. No device here takes any.
extern IOReturn IOHIDDeviceSetValue(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// Sends several elements their values.
extern IOReturn IOHIDDeviceSetValueMultiple(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple) API_AVAILABLE(macos(10.5));
/// Sends an element a value, and calls the program when that is done.
extern IOReturn IOHIDDeviceSetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Sends several elements their values, and calls the program when that is done.
extern IOReturn IOHIDDeviceSetValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// The latest value of an element. The device keeps it.
extern IOReturn IOHIDDeviceGetValue(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue) API_AVAILABLE(macos(10.5));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOHIDDeviceGetValueOptions : uint32_t;
typedef enum IOHIDDeviceGetValueOptions IOHIDDeviceGetValueOptions;

enum IOHIDDeviceGetValueOptions : uint32_t {
    kIOHIDDeviceGetValueWithUpdate = 131072,
    kIOHIDDeviceGetValueWithoutUpdate = 262144
};
#else
typedef uint32_t IOHIDDeviceGetValueOptions;

enum {
    kIOHIDDeviceGetValueWithUpdate = 131072,
    kIOHIDDeviceGetValueWithoutUpdate = 262144
};
#endif
/// The value of an element, with options for whether to ask the device for it.
IOReturn IOHIDDeviceGetValueWithOptions(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, uint32_t options) API_AVAILABLE(macos(10.13));
/// The values of several elements, by the elements.
extern IOReturn IOHIDDeviceCopyValueMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple) API_AVAILABLE(macos(10.5));
/// The value of an element, with a call to the program when it is there.
extern IOReturn IOHIDDeviceGetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// The values of several elements, with a call to the program when they are there.
extern IOReturn IOHIDDeviceCopyValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Sends a device a report. No device here takes any.
extern IOReturn IOHIDDeviceSetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength) API_AVAILABLE(macos(10.5));
/// Sends a device a report, and calls the program when that is done.
extern IOReturn IOHIDDeviceSetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength, CFTimeInterval timeout, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Copies a report of a device. The length says how much fits, and then how much there was.
extern IOReturn IOHIDDeviceGetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength) API_AVAILABLE(macos(10.5));
/// Copies a report of a device, and calls the program when it is there.
extern IOReturn IOHIDDeviceGetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength, CFTimeInterval timeout, IOHIDReportCallback _Nonnull callback, void * _Nonnull context) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
