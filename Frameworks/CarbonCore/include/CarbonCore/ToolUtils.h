#pragma once
#include <os/availability.h>
#include <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

extern Boolean BitTst(const void *bytePtr, long bitNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void BitSet(void *bytePtr, long bitNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern void BitClr(void *bytePtr, long bitNum) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long BitAnd(long value1, long value2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long BitOr(long value1, long value2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long BitXor(long value1, long value2) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long BitNot(long value) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern long BitShift(long value, short count) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));

#ifdef __cplusplus
}
#endif
