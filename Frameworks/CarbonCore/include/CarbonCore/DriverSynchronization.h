#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern Boolean CompareAndSwap(UInt32 oldValue, UInt32 newValue, UInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean TestAndClear(UInt32 bit, UInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern Boolean TestAndSet(UInt32 bit, UInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt8 IncrementAtomic8(SInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt8 DecrementAtomic8(SInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt8 AddAtomic8(SInt32 amount, SInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt8 BitAndAtomic8(UInt32 mask, UInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt8 BitOrAtomic8(UInt32 mask, UInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt8 BitXorAtomic8(UInt32 mask, UInt8 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 IncrementAtomic16(SInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 DecrementAtomic16(SInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt16 AddAtomic16(SInt32 amount, SInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt16 BitAndAtomic16(UInt32 mask, UInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt16 BitOrAtomic16(UInt32 mask, UInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt16 BitXorAtomic16(UInt32 mask, UInt16 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 IncrementAtomic(SInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 DecrementAtomic(SInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern SInt32 AddAtomic(SInt32 amount, SInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt32 BitAndAtomic(UInt32 mask, UInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt32 BitOrAtomic(UInt32 mask, UInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern UInt32 BitXorAtomic(UInt32 mask, UInt32 *address) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
