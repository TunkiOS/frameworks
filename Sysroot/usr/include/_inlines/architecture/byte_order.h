/* Inline functions of <architecture/byte_order.h>: byte swapping under the
 * names NeXT gave it. */
#ifndef _SYSROOT_INLINES_ARCHITECTURE_BYTE_ORDER_H_
#define _SYSROOT_INLINES_ARCHITECTURE_BYTE_ORDER_H_

/* Every function is private to the file that includes it, and all but
 * NXHostByteOrder are deprecated in favor of <libkern/OSByteOrder.h>. */
#define _SYSROOT_NX static __inline__ __attribute__((deprecated))

/* Reverse the bytes of an integer. */
_SYSROOT_NX unsigned short NXSwapShort(unsigned short inv) { return __builtin_bswap16(inv); }
_SYSROOT_NX unsigned int NXSwapInt(unsigned int inv) { return __builtin_bswap32(inv); }
_SYSROOT_NX unsigned long long NXSwapLongLong(unsigned long long inv) { return __builtin_bswap64(inv); }
_SYSROOT_NX unsigned long NXSwapLong(unsigned long inv) {
    return sizeof(inv) == 8 ? (unsigned long)__builtin_bswap64(inv)
                            : (unsigned long)__builtin_bswap32((unsigned int)inv);
}

/* Reverse the bytes of a floating-point value held as an integer. A float
 * takes the low 32 bits of its holder, whatever the holder's size. */
_SYSROOT_NX NXSwappedFloat NXSwapFloat(NXSwappedFloat x) { return __builtin_bswap32((unsigned int)x); }
_SYSROOT_NX NXSwappedDouble NXSwapDouble(NXSwappedDouble x) { return __builtin_bswap64(x); }

/* Between a floating-point value and its byte-reversed holder. */
_SYSROOT_NX NXSwappedFloat NXConvertHostFloatToSwapped(float x) {
    unsigned int bits;
    __builtin_memcpy(&bits, &x, sizeof(bits));
    return __builtin_bswap32(bits);
}
_SYSROOT_NX float NXConvertSwappedFloatToHost(NXSwappedFloat x) {
    unsigned int bits = __builtin_bswap32((unsigned int)x);
    float value;
    __builtin_memcpy(&value, &bits, sizeof(value));
    return value;
}
_SYSROOT_NX NXSwappedDouble NXConvertHostDoubleToSwapped(double x) {
    NXSwappedDouble bits;
    __builtin_memcpy(&bits, &x, sizeof(bits));
    return __builtin_bswap64(bits);
}
_SYSROOT_NX double NXConvertSwappedDoubleToHost(NXSwappedDouble x) {
    double value;
    x = __builtin_bswap64(x);
    __builtin_memcpy(&value, &x, sizeof(value));
    return value;
}

/* The byte order of the processor this is compiled for. */
static __inline__ enum NXByteOrder NXHostByteOrder(void) {
    return __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__ ? NX_BigEndian : NX_LittleEndian;
}

/* Between the host's order and big-endian: every processor served is little-endian, so
 * the bytes are reversed. */
_SYSROOT_NX unsigned short NXSwapBigShortToHost(unsigned short x) { return NXSwapShort(x); }
_SYSROOT_NX unsigned int NXSwapBigIntToHost(unsigned int x) { return NXSwapInt(x); }
_SYSROOT_NX unsigned long NXSwapBigLongToHost(unsigned long x) { return NXSwapLong(x); }
_SYSROOT_NX unsigned long long NXSwapBigLongLongToHost(unsigned long long x) { return NXSwapLongLong(x); }
_SYSROOT_NX double NXSwapBigDoubleToHost(NXSwappedDouble x) { return NXConvertSwappedDoubleToHost(x); }
_SYSROOT_NX float NXSwapBigFloatToHost(NXSwappedFloat x) { return NXConvertSwappedFloatToHost(x); }
_SYSROOT_NX unsigned short NXSwapHostShortToBig(unsigned short x) { return NXSwapShort(x); }
_SYSROOT_NX unsigned int NXSwapHostIntToBig(unsigned int x) { return NXSwapInt(x); }
_SYSROOT_NX unsigned long NXSwapHostLongToBig(unsigned long x) { return NXSwapLong(x); }
_SYSROOT_NX unsigned long long NXSwapHostLongLongToBig(unsigned long long x) { return NXSwapLongLong(x); }
_SYSROOT_NX NXSwappedDouble NXSwapHostDoubleToBig(double x) { return NXConvertHostDoubleToSwapped(x); }
_SYSROOT_NX NXSwappedFloat NXSwapHostFloatToBig(float x) { return NXConvertHostFloatToSwapped(x); }

/* Between the host's order and little-endian: the host's own order, so integers are
 * unchanged and floating-point values only change their holder. */
_SYSROOT_NX unsigned short NXSwapLittleShortToHost(unsigned short x) { return x; }
_SYSROOT_NX unsigned int NXSwapLittleIntToHost(unsigned int x) { return x; }
_SYSROOT_NX unsigned long NXSwapLittleLongToHost(unsigned long x) { return x; }
_SYSROOT_NX unsigned long long NXSwapLittleLongLongToHost(unsigned long long x) { return x; }
_SYSROOT_NX double NXSwapLittleDoubleToHost(NXSwappedDouble x) { return NXConvertSwappedDoubleToHost(NXSwapDouble(x)); }
_SYSROOT_NX float NXSwapLittleFloatToHost(NXSwappedFloat x) { return NXConvertSwappedFloatToHost(NXSwapFloat(x)); }
_SYSROOT_NX unsigned short NXSwapHostShortToLittle(unsigned short x) { return x; }
_SYSROOT_NX unsigned int NXSwapHostIntToLittle(unsigned int x) { return x; }
_SYSROOT_NX unsigned long NXSwapHostLongToLittle(unsigned long x) { return x; }
_SYSROOT_NX unsigned long long NXSwapHostLongLongToLittle(unsigned long long x) { return x; }
_SYSROOT_NX NXSwappedDouble NXSwapHostDoubleToLittle(double x) { return NXSwapDouble(NXConvertHostDoubleToSwapped(x)); }
_SYSROOT_NX NXSwappedFloat NXSwapHostFloatToLittle(float x) { return NXSwapFloat(NXConvertHostFloatToSwapped(x)); }

#undef _SYSROOT_NX

#endif
