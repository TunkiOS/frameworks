#pragma once
#include <os/availability.h>
#include <Availability.h>

#define MATH64_USE_INLINE 1

#ifdef __cplusplus
extern "C" {
#endif

extern SInt64 S64Absolute(SInt64 value);
extern SInt32 U64Compare(UInt64 left, UInt64 right) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
