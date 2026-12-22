#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID IOHIDDeviceGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDDeviceRef _Nullable IOHIDDeviceCreate(CFAllocatorRef _Nullable allocator, io_service_t service) API_AVAILABLE(macos(10.5));
extern io_service_t IOHIDDeviceGetService(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.6));
extern IOReturn IOHIDDeviceOpen(IOHIDDeviceRef _Nonnull device, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceClose(IOHIDDeviceRef _Nonnull device, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDDeviceConformsTo(IOHIDDeviceRef _Nonnull device, uint32_t usagePage, uint32_t usage) API_AVAILABLE(macos(10.5));
extern CFTypeRef _Nullable IOHIDDeviceGetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDDeviceSetProperty(IOHIDDeviceRef _Nonnull device, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) API_AVAILABLE(macos(10.5));
extern CFArrayRef _Nullable IOHIDDeviceCopyMatchingElements(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceScheduleWithRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceUnscheduleFromRunLoop(IOHIDDeviceRef _Nonnull device, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceSetDispatchQueue(IOHIDDeviceRef _Nonnull device, dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDDeviceSetCancelHandler(IOHIDDeviceRef _Nonnull device, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDDeviceActivate(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDDeviceCancel(IOHIDDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDDeviceRegisterRemovalCallback(IOHIDDeviceRef _Nonnull device, IOHIDCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceRegisterInputValueCallback(IOHIDDeviceRef _Nonnull device, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceRegisterInputReportCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceRegisterInputReportWithTimeStampCallback(IOHIDDeviceRef _Nonnull device, uint8_t * _Nonnull report, CFIndex reportLength, IOHIDReportWithTimeStampCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.10));
extern void IOHIDDeviceSetInputValueMatching(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nullable matching) API_AVAILABLE(macos(10.5));
extern void IOHIDDeviceSetInputValueMatchingMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nullable multiple) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetValue(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetValueMultiple(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFDictionaryRef _Nonnull multiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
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
IOReturn IOHIDDeviceGetValueWithOptions(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, uint32_t options) API_AVAILABLE(macos(10.13));
extern IOReturn IOHIDDeviceCopyValueMultiple(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceGetValueWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull * _Nonnull pValue, CFTimeInterval timeout, IOHIDValueCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceCopyValueMultipleWithCallback(IOHIDDeviceRef _Nonnull device, CFArrayRef _Nonnull elements, CFDictionaryRef _Nullable * _Nullable pMultiple, CFTimeInterval timeout, IOHIDValueMultipleCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceSetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, const uint8_t * _Nonnull report, CFIndex reportLength, CFTimeInterval timeout, IOHIDReportCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceGetReport(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDDeviceGetReportWithCallback(IOHIDDeviceRef _Nonnull device, IOHIDReportType reportType, CFIndex reportID, uint8_t * _Nonnull report, CFIndex * _Nonnull pReportLength, CFTimeInterval timeout, IOHIDReportCallback _Nonnull callback, void * _Nonnull context) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
