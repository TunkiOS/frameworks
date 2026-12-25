/* The inline functions of <Foundation/NSByteOrder.h>, over <libkern/OSByteOrder.h>. */
#ifndef _SYSROOT_INLINES_FOUNDATION_NSBYTEORDER_H_
#define _SYSROOT_INLINES_FOUNDATION_NSBYTEORDER_H_

/* The byte order this is compiled for. */
NS_INLINE long NSHostByteOrder(void) { return CFByteOrderGetCurrent(); }

/* The bytes in the other order. */
NS_INLINE unsigned short NSSwapShort(unsigned short inv) { return OSSwapInt16(inv); }
NS_INLINE unsigned int NSSwapInt(unsigned int inv) { return OSSwapInt32(inv); }
NS_INLINE unsigned long NSSwapLong(unsigned long inv) { return OSSwapInt64(inv); }
NS_INLINE unsigned long long NSSwapLongLong(unsigned long long inv) { return OSSwapInt64(inv); }

/* Between a given order and the host's. */
NS_INLINE unsigned short NSSwapBigShortToHost(unsigned short x) { return OSSwapBigToHostInt16(x); }
NS_INLINE unsigned int NSSwapBigIntToHost(unsigned int x) { return OSSwapBigToHostInt32(x); }
NS_INLINE unsigned long NSSwapBigLongToHost(unsigned long x) { return OSSwapBigToHostInt64(x); }
NS_INLINE unsigned long long NSSwapBigLongLongToHost(unsigned long long x) { return OSSwapBigToHostInt64(x); }
NS_INLINE unsigned short NSSwapHostShortToBig(unsigned short x) { return OSSwapHostToBigInt16(x); }
NS_INLINE unsigned int NSSwapHostIntToBig(unsigned int x) { return OSSwapHostToBigInt32(x); }
NS_INLINE unsigned long NSSwapHostLongToBig(unsigned long x) { return OSSwapHostToBigInt64(x); }
NS_INLINE unsigned long long NSSwapHostLongLongToBig(unsigned long long x) { return OSSwapHostToBigInt64(x); }
NS_INLINE unsigned short NSSwapLittleShortToHost(unsigned short x) { return OSSwapLittleToHostInt16(x); }
NS_INLINE unsigned int NSSwapLittleIntToHost(unsigned int x) { return OSSwapLittleToHostInt32(x); }
NS_INLINE unsigned long NSSwapLittleLongToHost(unsigned long x) { return OSSwapLittleToHostInt64(x); }
NS_INLINE unsigned long long NSSwapLittleLongLongToHost(unsigned long long x) { return OSSwapLittleToHostInt64(x); }
NS_INLINE unsigned short NSSwapHostShortToLittle(unsigned short x) { return OSSwapHostToLittleInt16(x); }
NS_INLINE unsigned int NSSwapHostIntToLittle(unsigned int x) { return OSSwapHostToLittleInt32(x); }
NS_INLINE unsigned long NSSwapHostLongToLittle(unsigned long x) { return OSSwapHostToLittleInt64(x); }
NS_INLINE unsigned long long NSSwapHostLongLongToLittle(unsigned long long x) { return OSSwapHostToLittleInt64(x); }

/* The swapped types hold the bits of a floating-point number as they are:
   converting does not swap them, which the functions after these do. */
NS_INLINE NSSwappedFloat NSConvertHostFloatToSwapped(float x) {
    NSSwappedFloat bits;
    __builtin_memcpy(&bits, &x, sizeof(bits));
    return bits;
}

NS_INLINE float NSConvertSwappedFloatToHost(NSSwappedFloat x) {
    float value;
    __builtin_memcpy(&value, &x, sizeof(value));
    return value;
}

NS_INLINE NSSwappedFloat NSSwapFloat(NSSwappedFloat x) {
    x.v = NSSwapInt(x.v);
    return x;
}

NS_INLINE float NSSwapBigFloatToHost(NSSwappedFloat x) {
    x.v = NSSwapBigIntToHost(x.v);
    return NSConvertSwappedFloatToHost(x);
}

NS_INLINE NSSwappedFloat NSSwapHostFloatToBig(float x) {
    NSSwappedFloat bits = NSConvertHostFloatToSwapped(x);
    bits.v = NSSwapHostIntToBig(bits.v);
    return bits;
}

NS_INLINE float NSSwapLittleFloatToHost(NSSwappedFloat x) {
    x.v = NSSwapLittleIntToHost(x.v);
    return NSConvertSwappedFloatToHost(x);
}

NS_INLINE NSSwappedFloat NSSwapHostFloatToLittle(float x) {
    NSSwappedFloat bits = NSConvertHostFloatToSwapped(x);
    bits.v = NSSwapHostIntToLittle(bits.v);
    return bits;
}

NS_INLINE NSSwappedDouble NSConvertHostDoubleToSwapped(double x) {
    NSSwappedDouble bits;
    __builtin_memcpy(&bits, &x, sizeof(bits));
    return bits;
}

NS_INLINE double NSConvertSwappedDoubleToHost(NSSwappedDouble x) {
    double value;
    __builtin_memcpy(&value, &x, sizeof(value));
    return value;
}

NS_INLINE NSSwappedDouble NSSwapDouble(NSSwappedDouble x) {
    x.v = NSSwapLongLong(x.v);
    return x;
}

NS_INLINE double NSSwapBigDoubleToHost(NSSwappedDouble x) {
    x.v = NSSwapBigLongLongToHost(x.v);
    return NSConvertSwappedDoubleToHost(x);
}

NS_INLINE NSSwappedDouble NSSwapHostDoubleToBig(double x) {
    NSSwappedDouble bits = NSConvertHostDoubleToSwapped(x);
    bits.v = NSSwapHostLongLongToBig(bits.v);
    return bits;
}

NS_INLINE double NSSwapLittleDoubleToHost(NSSwappedDouble x) {
    x.v = NSSwapLittleLongLongToHost(x.v);
    return NSConvertSwappedDoubleToHost(x);
}

NS_INLINE NSSwappedDouble NSSwapHostDoubleToLittle(double x) {
    NSSwappedDouble bits = NSConvertHostDoubleToSwapped(x);
    bits.v = NSSwapHostLongLongToLittle(bits.v);
    return bits;
}

#endif
