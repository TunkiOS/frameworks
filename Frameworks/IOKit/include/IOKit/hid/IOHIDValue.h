#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>
#include <IOKit/hid/IOHIDKeys.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The type of a value.
extern CFTypeID IOHIDValueGetTypeID(void) API_AVAILABLE(macos(10.5));
/// A value of an element from a number.
extern IOHIDValueRef _Nonnull IOHIDValueCreateWithIntegerValue(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, CFIndex value) API_AVAILABLE(macos(10.5));
/// A value of an element from bytes, the lowest first.
extern IOHIDValueRef _Nullable IOHIDValueCreateWithBytes(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) API_AVAILABLE(macos(10.5));
/// A value of an element from bytes that stay the program's.
extern IOHIDValueRef _Nullable IOHIDValueCreateWithBytesNoCopy(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) API_AVAILABLE(macos(10.5));
/// The element of a value.
extern IOHIDElementRef _Nonnull IOHIDValueGetElement(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// When the value was taken, in the units of `mach_absolute_time`.
extern uint64_t IOHIDValueGetTimeStamp(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// The size of a value, in bytes.
extern CFIndex IOHIDValueGetLength(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// The bytes of a value, which stay as long as it does.
extern const uint8_t * _Nonnull IOHIDValueGetBytePtr(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// The value as a number.
extern CFIndex IOHIDValueGetIntegerValue(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
/// The value in the element's units, or after its calibration.
extern double_t IOHIDValueGetScaledValue(IOHIDValueRef _Nonnull value, IOHIDValueScaleType type) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
