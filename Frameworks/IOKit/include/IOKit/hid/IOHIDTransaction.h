#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) IOHIDTransactionOptions : uint32_t;
typedef enum IOHIDTransactionOptions IOHIDTransactionOptions;

enum IOHIDTransactionOptions : uint32_t {
    kIOHIDTransactionOptionsNone = 0,
    kIOHIDTransactionOptionsWeakDevice = 1
};
#else
typedef uint32_t IOHIDTransactionOptions;

enum {
    kIOHIDTransactionOptionsNone = 0,
    kIOHIDTransactionOptionsWeakDevice = 1
};
#endif
struct __attribute__((objc_bridge(id))) __IOHIDTransaction;
typedef struct __IOHIDTransaction *IOHIDTransactionRef;
extern CFTypeID IOHIDTransactionGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDTransactionRef _Nullable IOHIDTransactionCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, IOHIDTransactionDirectionType direction, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOHIDDeviceRef _Nonnull IOHIDTransactionGetDevice(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
extern IOHIDTransactionDirectionType IOHIDTransactionGetDirection(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
extern void IOHIDTransactionSetDirection(IOHIDTransactionRef _Nonnull transaction, IOHIDTransactionDirectionType direction) API_AVAILABLE(macos(10.5));
extern void IOHIDTransactionAddElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern void IOHIDTransactionRemoveElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDTransactionContainsElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern void IOHIDTransactionScheduleWithRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) __attribute__((deprecated("No longer supported.")));
extern void IOHIDTransactionUnscheduleFromRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) __attribute__((deprecated("No longer supported.")));
extern void IOHIDTransactionSetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nullable IOHIDTransactionGetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDTransactionCommit(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
extern IOReturn IOHIDTransactionCommitWithCallback(IOHIDTransactionRef _Nonnull transaction, CFTimeInterval timeout, IOHIDCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern void IOHIDTransactionClear(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
