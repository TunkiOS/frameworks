/* The inline functions of <CoreFoundation/CFByteOrder.h>, over <libkern/OSByteOrder.h>. */
#ifndef _SYSROOT_INLINES_COREFOUNDATION_CFBYTEORDER_H_
#define _SYSROOT_INLINES_COREFOUNDATION_CFBYTEORDER_H_

/* The byte order this is compiled for. */
CF_INLINE CFByteOrder CFByteOrderGetCurrent(void) {
#if defined(__BIG_ENDIAN__)
    return CFByteOrderBigEndian;
#else
    return CFByteOrderLittleEndian;
#endif
}

/* The bytes in the other order. */
CF_INLINE uint16_t CFSwapInt16(uint16_t arg) { return OSSwapInt16(arg); }
CF_INLINE uint32_t CFSwapInt32(uint32_t arg) { return OSSwapInt32(arg); }
CF_INLINE uint64_t CFSwapInt64(uint64_t arg) { return OSSwapInt64(arg); }

/* Between a given order and the host's. */
CF_INLINE uint16_t CFSwapInt16BigToHost(uint16_t arg) { return OSSwapBigToHostInt16(arg); }
CF_INLINE uint16_t CFSwapInt16HostToBig(uint16_t arg) { return OSSwapHostToBigInt16(arg); }
CF_INLINE uint16_t CFSwapInt16LittleToHost(uint16_t arg) { return OSSwapLittleToHostInt16(arg); }
CF_INLINE uint16_t CFSwapInt16HostToLittle(uint16_t arg) { return OSSwapHostToLittleInt16(arg); }
CF_INLINE uint32_t CFSwapInt32BigToHost(uint32_t arg) { return OSSwapBigToHostInt32(arg); }
CF_INLINE uint32_t CFSwapInt32HostToBig(uint32_t arg) { return OSSwapHostToBigInt32(arg); }
CF_INLINE uint32_t CFSwapInt32LittleToHost(uint32_t arg) { return OSSwapLittleToHostInt32(arg); }
CF_INLINE uint32_t CFSwapInt32HostToLittle(uint32_t arg) { return OSSwapHostToLittleInt32(arg); }
CF_INLINE uint64_t CFSwapInt64BigToHost(uint64_t arg) { return OSSwapBigToHostInt64(arg); }
CF_INLINE uint64_t CFSwapInt64HostToBig(uint64_t arg) { return OSSwapHostToBigInt64(arg); }
CF_INLINE uint64_t CFSwapInt64LittleToHost(uint64_t arg) { return OSSwapLittleToHostInt64(arg); }
CF_INLINE uint64_t CFSwapInt64HostToLittle(uint64_t arg) { return OSSwapHostToLittleInt64(arg); }

/* The swapped types hold the bits of a floating-point number in big-endian
   order, so that no invalid number passes through a floating-point
   register. */
CF_INLINE CFSwappedFloat32 CFConvertFloat32HostToSwapped(Float32 arg) {
    CFSwappedFloat32 swapped;
    __builtin_memcpy(&swapped, &arg, sizeof(swapped));
    swapped.v = OSSwapHostToBigInt32(swapped.v);
    return swapped;
}

CF_INLINE Float32 CFConvertFloat32SwappedToHost(CFSwappedFloat32 arg) {
    Float32 value;
    arg.v = OSSwapBigToHostInt32(arg.v);
    __builtin_memcpy(&value, &arg, sizeof(value));
    return value;
}

CF_INLINE CFSwappedFloat64 CFConvertFloat64HostToSwapped(Float64 arg) {
    CFSwappedFloat64 swapped;
    __builtin_memcpy(&swapped, &arg, sizeof(swapped));
    swapped.v = OSSwapHostToBigInt64(swapped.v);
    return swapped;
}

CF_INLINE Float64 CFConvertFloat64SwappedToHost(CFSwappedFloat64 arg) {
    Float64 value;
    arg.v = OSSwapBigToHostInt64(arg.v);
    __builtin_memcpy(&value, &arg, sizeof(value));
    return value;
}

CF_INLINE CFSwappedFloat32 CFConvertFloatHostToSwapped(float arg) {
    CFSwappedFloat32 swapped;
    __builtin_memcpy(&swapped, &arg, sizeof(swapped));
    swapped.v = OSSwapHostToBigInt32(swapped.v);
    return swapped;
}

CF_INLINE float CFConvertFloatSwappedToHost(CFSwappedFloat32 arg) {
    float value;
    arg.v = OSSwapBigToHostInt32(arg.v);
    __builtin_memcpy(&value, &arg, sizeof(value));
    return value;
}

CF_INLINE CFSwappedFloat64 CFConvertDoubleHostToSwapped(double arg) {
    CFSwappedFloat64 swapped;
    __builtin_memcpy(&swapped, &arg, sizeof(swapped));
    swapped.v = OSSwapHostToBigInt64(swapped.v);
    return swapped;
}

CF_INLINE double CFConvertDoubleSwappedToHost(CFSwappedFloat64 arg) {
    double value;
    arg.v = OSSwapBigToHostInt64(arg.v);
    __builtin_memcpy(&value, &arg, sizeof(value));
    return value;
}

#endif
