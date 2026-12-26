/* Bit vectors: arrays of bits. In bytes, the first bit is the highest of the
 * first byte. See "CFBitVector" and "CFMutableBitVector" in Apple's Core
 * Foundation documentation. */
#ifndef _SYSROOT_CF_BITVECTOR_H
#define _SYSROOT_CF_BITVECTOR_H

#include <CoreFoundation/CFBase.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED

struct CF_BRIDGED_TYPE(id) CF_BRIDGED_MUTABLE_TYPE(id) __CFBitVector;
typedef const struct __CFBitVector *CFBitVectorRef;
typedef struct __CFBitVector *CFMutableBitVectorRef;

/* 0 or 1. */
typedef UInt32 CFBit;

/* Making vectors. A mutable one is empty until its count is set. */
CF_EXPORT CFTypeID CFBitVectorGetTypeID(void);
CF_EXPORT CFBitVectorRef CFBitVectorCreate(CFAllocatorRef allocator, const UInt8 *bytes, CFIndex count);
CF_EXPORT CFBitVectorRef CFBitVectorCreateCopy(CFAllocatorRef allocator, CFBitVectorRef vector);
CF_EXPORT CFMutableBitVectorRef CFBitVectorCreateMutable(CFAllocatorRef allocator, CFIndex capacity);
CF_EXPORT CFMutableBitVectorRef CFBitVectorCreateMutableCopy(CFAllocatorRef allocator, CFIndex capacity,
                                                             CFBitVectorRef vector);

/* Reading, and searching from either end. */
CF_EXPORT CFIndex CFBitVectorGetCount(CFBitVectorRef vector);
CF_EXPORT CFBit CFBitVectorGetBitAtIndex(CFBitVectorRef vector, CFIndex index);
CF_EXPORT void CFBitVectorGetBits(CFBitVectorRef vector, CFRange range, UInt8 *bytes);
CF_EXPORT CFIndex CFBitVectorGetCountOfBit(CFBitVectorRef vector, CFRange range, CFBit bit);
CF_EXPORT Boolean CFBitVectorContainsBit(CFBitVectorRef vector, CFRange range, CFBit bit);
CF_EXPORT CFIndex CFBitVectorGetFirstIndexOfBit(CFBitVectorRef vector, CFRange range, CFBit bit);
CF_EXPORT CFIndex CFBitVectorGetLastIndexOfBit(CFBitVectorRef vector, CFRange range, CFBit bit);

/* Changing. */
CF_EXPORT void CFBitVectorSetCount(CFMutableBitVectorRef vector, CFIndex count);
CF_EXPORT void CFBitVectorSetBitAtIndex(CFMutableBitVectorRef vector, CFIndex index, CFBit bit);
CF_EXPORT void CFBitVectorSetBits(CFMutableBitVectorRef vector, CFRange range, CFBit bit);
CF_EXPORT void CFBitVectorSetAllBits(CFMutableBitVectorRef vector, CFBit bit);
CF_EXPORT void CFBitVectorFlipBitAtIndex(CFMutableBitVectorRef vector, CFIndex index);
CF_EXPORT void CFBitVectorFlipBits(CFMutableBitVectorRef vector, CFRange range);

CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
