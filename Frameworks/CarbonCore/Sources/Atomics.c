// DriverSynchronization.h: atomic operations on a program's own memory, which Swift can't declare. Each returns what was
// there before, and orders the memory accesses around it.
#ifdef __APPLE__
#include <CarbonCore/CarbonCore.h>
#else
#include "ClassicTypes.h"
#endif

/// Adds to a number.
SInt32 AddAtomic(SInt32 amount, SInt32 *address) { return __atomic_fetch_add(address, amount, __ATOMIC_SEQ_CST); }
SInt16 AddAtomic16(SInt32 amount, SInt16 *address) { return __atomic_fetch_add(address, (SInt16)amount, __ATOMIC_SEQ_CST); }
SInt8 AddAtomic8(SInt32 amount, SInt8 *address) { return __atomic_fetch_add(address, (SInt8)amount, __ATOMIC_SEQ_CST); }

/// Adds 1 to a number.
SInt32 IncrementAtomic(SInt32 *address) { return AddAtomic(1, address); }
SInt16 IncrementAtomic16(SInt16 *address) { return AddAtomic16(1, address); }
SInt8 IncrementAtomic8(SInt8 *address) { return AddAtomic8(1, address); }

/// Takes 1 from a number.
SInt32 DecrementAtomic(SInt32 *address) { return AddAtomic(-1, address); }
SInt16 DecrementAtomic16(SInt16 *address) { return AddAtomic16(-1, address); }
SInt8 DecrementAtomic8(SInt8 *address) { return AddAtomic8(-1, address); }

/// Keeps the bits that a mask has.
UInt32 BitAndAtomic(UInt32 mask, UInt32 *address) { return __atomic_fetch_and(address, mask, __ATOMIC_SEQ_CST); }
UInt16 BitAndAtomic16(UInt32 mask, UInt16 *address) { return __atomic_fetch_and(address, (UInt16)mask, __ATOMIC_SEQ_CST); }
UInt8 BitAndAtomic8(UInt32 mask, UInt8 *address) { return __atomic_fetch_and(address, (UInt8)mask, __ATOMIC_SEQ_CST); }

/// Sets the bits that a mask has.
UInt32 BitOrAtomic(UInt32 mask, UInt32 *address) { return __atomic_fetch_or(address, mask, __ATOMIC_SEQ_CST); }
UInt16 BitOrAtomic16(UInt32 mask, UInt16 *address) { return __atomic_fetch_or(address, (UInt16)mask, __ATOMIC_SEQ_CST); }
UInt8 BitOrAtomic8(UInt32 mask, UInt8 *address) { return __atomic_fetch_or(address, (UInt8)mask, __ATOMIC_SEQ_CST); }

/// Changes the bits that a mask has.
UInt32 BitXorAtomic(UInt32 mask, UInt32 *address) { return __atomic_fetch_xor(address, mask, __ATOMIC_SEQ_CST); }
UInt16 BitXorAtomic16(UInt32 mask, UInt16 *address) { return __atomic_fetch_xor(address, (UInt16)mask, __ATOMIC_SEQ_CST); }
UInt8 BitXorAtomic8(UInt32 mask, UInt8 *address) { return __atomic_fetch_xor(address, (UInt8)mask, __ATOMIC_SEQ_CST); }

/// Stores a new number where the old one is, and tells whether it was.
Boolean CompareAndSwap(UInt32 oldValue, UInt32 newValue, UInt32 *address) {
    return __atomic_compare_exchange_n(address, &oldValue, newValue, 0, __ATOMIC_SEQ_CST, __ATOMIC_SEQ_CST);
}

/// Sets or clears a bit, counted from the most significant one of the first byte, and tells whether it was set.
Boolean TestAndSet(UInt32 bit, UInt8 *address) {
    UInt8 mask = 0x80 >> (bit % 8);
    return (__atomic_fetch_or(address + bit / 8, mask, __ATOMIC_SEQ_CST) & mask) != 0;
}
Boolean TestAndClear(UInt32 bit, UInt8 *address) {
    UInt8 mask = 0x80 >> (bit % 8);
    return (__atomic_fetch_and(address + bit / 8, (UInt8)~mask, __ATOMIC_SEQ_CST) & mask) != 0;
}
