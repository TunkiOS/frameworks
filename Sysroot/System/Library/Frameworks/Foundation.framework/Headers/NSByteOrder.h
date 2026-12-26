/* Numbers in the other byte order. See "Byte Ordering" among Foundation's
 * functions in Apple's documentation. */
#ifndef _SYSROOT_NS_BYTE_ORDER_H
#define _SYSROOT_NS_BYTE_ORDER_H

#include <CoreFoundation/CFByteOrder.h>
#include <Foundation/NSObjCRuntime.h>

enum {
    NS_UnknownByteOrder = CFByteOrderUnknown,
    NS_LittleEndian = CFByteOrderLittleEndian,
    NS_BigEndian = CFByteOrderBigEndian
};

NS_INLINE long NSHostByteOrder(void) { return NS_LittleEndian; }

/* An integer turned round, and to and from a given order. This machine is
 * little-endian, so only the big-endian ones do anything. */
#define _SYSROOT_NS_SWAPS(Name, type, swap) \
    NS_INLINE type NSSwap##Name(type value) { return (type)swap(value); } \
    NS_INLINE type NSSwapBig##Name##ToHost(type value) { return (type)swap(value); } \
    NS_INLINE type NSSwapHost##Name##ToBig(type value) { return (type)swap(value); } \
    NS_INLINE type NSSwapLittle##Name##ToHost(type value) { return value; } \
    NS_INLINE type NSSwapHost##Name##ToLittle(type value) { return value; }

_SYSROOT_NS_SWAPS(Short, unsigned short, __builtin_bswap16)
_SYSROOT_NS_SWAPS(Int, unsigned int, __builtin_bswap32)
_SYSROOT_NS_SWAPS(Long, unsigned long, __builtin_bswap64)
_SYSROOT_NS_SWAPS(LongLong, unsigned long long, __builtin_bswap64)

/* A floating-point number in the other order may be no number at all, and
 * would not survive being held as one: its bits are kept in an integer. */
typedef struct { unsigned int v; } NSSwappedFloat;
typedef struct { unsigned long long v; } NSSwappedDouble;

#define _SYSROOT_NS_FLOAT_SWAPS(Name, type, swap) \
    /* The same bits as an integer and back, in this machine's order. */ \
    NS_INLINE NSSwapped##Name NSConvertHost##Name##ToSwapped(type value) { \
        NSSwapped##Name bits; \
        __builtin_memcpy(&bits, &value, sizeof bits); \
        return bits; \
    } \
    NS_INLINE type NSConvertSwapped##Name##ToHost(NSSwapped##Name bits) { \
        type value; \
        __builtin_memcpy(&value, &bits, sizeof value); \
        return value; \
    } \
    NS_INLINE NSSwapped##Name NSSwap##Name(NSSwapped##Name bits) { \
        bits.v = swap(bits.v); \
        return bits; \
    } \
    NS_INLINE type NSSwapBig##Name##ToHost(NSSwapped##Name bits) { \
        return NSConvertSwapped##Name##ToHost(NSSwap##Name(bits)); \
    } \
    NS_INLINE NSSwapped##Name NSSwapHost##Name##ToBig(type value) { \
        return NSSwap##Name(NSConvertHost##Name##ToSwapped(value)); \
    } \
    NS_INLINE type NSSwapLittle##Name##ToHost(NSSwapped##Name bits) { return NSConvertSwapped##Name##ToHost(bits); } \
    NS_INLINE NSSwapped##Name NSSwapHost##Name##ToLittle(type value) { return NSConvertHost##Name##ToSwapped(value); }

_SYSROOT_NS_FLOAT_SWAPS(Float, float, __builtin_bswap32)
_SYSROOT_NS_FLOAT_SWAPS(Double, double, __builtin_bswap64)

#endif
