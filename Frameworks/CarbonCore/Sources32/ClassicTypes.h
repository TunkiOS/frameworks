// The C types that the 32-bit CarbonCore's C sources use, as a 32-bit Mac's
// MacTypes.h sizes them.
#ifndef CARBONCORE_CLASSIC_TYPES_H
#define CARBONCORE_CLASSIC_TYPES_H

#include <stdint.h>

typedef int8_t SInt8;
typedef uint8_t UInt8;
typedef int16_t SInt16;
typedef uint16_t UInt16;
typedef int32_t SInt32;
typedef uint32_t UInt32;
typedef uint64_t UInt64;
typedef unsigned char Boolean;
typedef SInt32 Duration;

/// A 64-bit number as two words, in the processor's order.
typedef struct {
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
    UInt32 hi, lo;
#else
    UInt32 lo, hi;
#endif
} UnsignedWide;
typedef UnsignedWide AbsoluteTime;
typedef UnsignedWide Nanoseconds;

#endif
