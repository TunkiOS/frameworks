#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>
#include <IOKit/hid/IOHIDKeys.h>

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID IOHIDValueGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nonnull IOHIDValueCreateWithIntegerValue(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, CFIndex value) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nullable IOHIDValueCreateWithBytes(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nullable IOHIDValueCreateWithBytesNoCopy(CFAllocatorRef _Nullable allocator, IOHIDElementRef _Nonnull element, uint64_t timeStamp, const uint8_t * _Nonnull bytes, CFIndex length) API_AVAILABLE(macos(10.5));
extern IOHIDElementRef _Nonnull IOHIDValueGetElement(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern uint64_t IOHIDValueGetTimeStamp(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDValueGetLength(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern const uint8_t * _Nonnull IOHIDValueGetBytePtr(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDValueGetIntegerValue(IOHIDValueRef _Nonnull value) API_AVAILABLE(macos(10.5));
extern double_t IOHIDValueGetScaledValue(IOHIDValueRef _Nonnull value, IOHIDValueScaleType type) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
