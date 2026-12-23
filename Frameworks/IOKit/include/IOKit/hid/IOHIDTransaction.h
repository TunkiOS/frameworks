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
/// The type of a transaction.
extern CFTypeID IOHIDTransactionGetTypeID(void) API_AVAILABLE(macos(10.5));
/// A transaction, which handles the values of several elements at once.
extern IOHIDTransactionRef _Nullable IOHIDTransactionCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, IOHIDTransactionDirectionType direction, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// The device of a transaction.
extern IOHIDDeviceRef _Nonnull IOHIDTransactionGetDevice(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
/// Whether values go to the device or come from it.
extern IOHIDTransactionDirectionType IOHIDTransactionGetDirection(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
/// Changes whether values go to the device or come from it.
extern void IOHIDTransactionSetDirection(IOHIDTransactionRef _Nonnull transaction, IOHIDTransactionDirectionType direction) API_AVAILABLE(macos(10.5));
/// Adds an element. One that only gives values isn't taken for values that go to the device.
extern void IOHIDTransactionAddElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Takes an element out.
extern void IOHIDTransactionRemoveElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether an element is in the transaction.
extern Boolean IOHIDTransactionContainsElement(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Has a transaction call the program on a run loop. It has no effect here: the device's is used.
extern void IOHIDTransactionScheduleWithRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) __attribute__((deprecated("No longer supported.")));
/// Ends what `IOHIDTransactionScheduleWithRunLoop` began.
extern void IOHIDTransactionUnscheduleFromRunLoop(IOHIDTransactionRef _Nonnull transaction, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) __attribute__((deprecated("No longer supported.")));
/// Sets the value that an element is to be sent, or its default.
extern void IOHIDTransactionSetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOHIDValueRef _Nonnull value, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// The value of an element, or null.
extern IOHIDValueRef _Nullable IOHIDTransactionGetValue(IOHIDTransactionRef _Nonnull transaction, IOHIDElementRef _Nonnull element, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// Sends or fetches the values.
extern IOReturn IOHIDTransactionCommit(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));
/// Sends or fetches the values, and calls the program when that is done.
extern IOReturn IOHIDTransactionCommitWithCallback(IOHIDTransactionRef _Nonnull transaction, CFTimeInterval timeout, IOHIDCallback _Nullable callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Takes out all elements and values.
extern void IOHIDTransactionClear(IOHIDTransactionRef _Nonnull transaction) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
