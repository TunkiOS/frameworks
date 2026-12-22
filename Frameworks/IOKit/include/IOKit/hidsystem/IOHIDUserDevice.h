#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/hid/IOHIDKeys.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDUserDevice;
typedef struct __IOHIDUserDevice *IOHIDUserDeviceRef;
typedef IOReturn (^IOHIDUserDeviceSetReportBlock)(IOHIDReportType, uint32_t, const uint8_t * _Nonnull, CFIndex);
typedef IOReturn (^IOHIDUserDeviceGetReportBlock)(IOHIDReportType, uint32_t, uint8_t * _Nonnull, CFIndex * _Nonnull);
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) IOHIDUserDeviceOptions : IOOptionBits;
typedef enum IOHIDUserDeviceOptions IOHIDUserDeviceOptions;

enum IOHIDUserDeviceOptions : IOOptionBits {
    IOHIDUserDeviceOptionsCreateOnActivate = 1 << 0
};
#else
typedef IOOptionBits IOHIDUserDeviceOptions;

enum {
    IOHIDUserDeviceOptionsCreateOnActivate = 1 << 0
};
#endif
extern CFTypeID IOHIDUserDeviceGetTypeID(void);
extern IOHIDUserDeviceRef _Nullable IOHIDUserDeviceCreateWithProperties(CFAllocatorRef _Nullable allocator, CFDictionaryRef _Nonnull properties, IOOptionBits options) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceRegisterGetReportBlock(IOHIDUserDeviceRef _Nonnull device, IOHIDUserDeviceGetReportBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceRegisterSetReportBlock(IOHIDUserDeviceRef _Nonnull device, IOHIDUserDeviceSetReportBlock _Nonnull block) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceSetDispatchQueue(IOHIDUserDeviceRef _Nonnull device, dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceSetCancelHandler(IOHIDUserDeviceRef _Nonnull device, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceActivate(IOHIDUserDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDUserDeviceCancel(IOHIDUserDeviceRef _Nonnull device) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern CFTypeRef _Nullable IOHIDUserDeviceCopyProperty(IOHIDUserDeviceRef _Nonnull device, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern Boolean IOHIDUserDeviceSetProperty(IOHIDUserDeviceRef _Nonnull device, CFStringRef _Nonnull key, CFTypeRef _Nonnull property) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern IOReturn IOHIDUserDeviceHandleReportWithTimeStamp(IOHIDUserDeviceRef _Nonnull device, uint64_t timestamp, const uint8_t * _Nonnull report, CFIndex reportLength) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));

#ifdef __cplusplus
}
#endif
