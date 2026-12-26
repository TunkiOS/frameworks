/*
 * The atomic operations, spin locks and lists of atomic(3) and spinlock(3).
 * All but the lists have been replaced: by <stdatomic.h>, and by
 * os_unfair_lock of <os/lock.h>. They stay for the programs that have them.
 *
 * Each has a second form, with Barrier in its name, that also keeps other
 * loads and stores of the thread from moving past it.
 */
#ifndef _SYSROOT_LIBKERN_OSATOMIC_H
#define _SYSROOT_LIBKERN_OSATOMIC_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <sys/cdefs.h>

/* A 64-bit number at an address that is a multiple of 8. */
typedef int64_t __attribute__((__aligned__(8))) OSAtomic_int64_aligned64_t;

/* A lock whose waiters spin: 0 is open. */
typedef int32_t OSSpinLock;
#define OS_SPINLOCK_INIT 0

/* A list that threads put things in and take them from without a lock: last
 * in, first out; and the same in order. */
typedef volatile struct {
    void *opaque1;
    long opaque2;
} __attribute__((__aligned__(16))) OSQueueHead;
typedef volatile struct {
    void *opaque1;
    void *opaque2;
    int opaque3;
} __attribute__((__aligned__(16))) OSFifoQueueHead;
#define OS_ATOMIC_QUEUE_INIT { NULL, 0 }
#define OS_ATOMIC_FIFO_QUEUE_INIT { NULL, NULL, 0 }

__BEGIN_DECLS

/* Sums. The result is the new value. */
int32_t OSAtomicAdd32(int32_t, volatile int32_t *);
int32_t OSAtomicAdd32Barrier(int32_t, volatile int32_t *);
int32_t OSAtomicIncrement32(volatile int32_t *);
int32_t OSAtomicIncrement32Barrier(volatile int32_t *);
int32_t OSAtomicDecrement32(volatile int32_t *);
int32_t OSAtomicDecrement32Barrier(volatile int32_t *);
int64_t OSAtomicAdd64(int64_t, volatile OSAtomic_int64_aligned64_t *);
int64_t OSAtomicAdd64Barrier(int64_t, volatile OSAtomic_int64_aligned64_t *);
int64_t OSAtomicIncrement64(volatile OSAtomic_int64_aligned64_t *);
int64_t OSAtomicIncrement64Barrier(volatile OSAtomic_int64_aligned64_t *);
int64_t OSAtomicDecrement64(volatile OSAtomic_int64_aligned64_t *);
int64_t OSAtomicDecrement64Barrier(volatile OSAtomic_int64_aligned64_t *);

/* Bits. The result is the new value, or with Orig the one before. */
int32_t OSAtomicOr32(uint32_t, volatile uint32_t *);
int32_t OSAtomicOr32Barrier(uint32_t, volatile uint32_t *);
int32_t OSAtomicOr32Orig(uint32_t, volatile uint32_t *);
int32_t OSAtomicOr32OrigBarrier(uint32_t, volatile uint32_t *);
int32_t OSAtomicAnd32(uint32_t, volatile uint32_t *);
int32_t OSAtomicAnd32Barrier(uint32_t, volatile uint32_t *);
int32_t OSAtomicAnd32Orig(uint32_t, volatile uint32_t *);
int32_t OSAtomicAnd32OrigBarrier(uint32_t, volatile uint32_t *);
int32_t OSAtomicXor32(uint32_t, volatile uint32_t *);
int32_t OSAtomicXor32Barrier(uint32_t, volatile uint32_t *);
int32_t OSAtomicXor32Orig(uint32_t, volatile uint32_t *);
int32_t OSAtomicXor32OrigBarrier(uint32_t, volatile uint32_t *);

/* Storing the second value if the first is there; whether it was. */
bool OSAtomicCompareAndSwap32(int32_t, int32_t, volatile int32_t *);
bool OSAtomicCompareAndSwap32Barrier(int32_t, int32_t, volatile int32_t *);
bool OSAtomicCompareAndSwap64(int64_t, int64_t, volatile OSAtomic_int64_aligned64_t *);
bool OSAtomicCompareAndSwap64Barrier(int64_t, int64_t, volatile OSAtomic_int64_aligned64_t *);
bool OSAtomicCompareAndSwapInt(int, int, volatile int *);
bool OSAtomicCompareAndSwapIntBarrier(int, int, volatile int *);
bool OSAtomicCompareAndSwapLong(long, long, volatile long *);
bool OSAtomicCompareAndSwapLongBarrier(long, long, volatile long *);
bool OSAtomicCompareAndSwapPtr(void *, void *, void *volatile *);
bool OSAtomicCompareAndSwapPtrBarrier(void *, void *, void *volatile *);

/* One bit, counted from the highest of the first byte; what it was. */
bool OSAtomicTestAndSet(uint32_t, volatile void *);
bool OSAtomicTestAndSetBarrier(uint32_t, volatile void *);
bool OSAtomicTestAndClear(uint32_t, volatile void *);
bool OSAtomicTestAndClearBarrier(uint32_t, volatile void *);

void OSMemoryBarrier(void);

/* Spin locks. */
bool OSSpinLockTry(volatile OSSpinLock *);
void OSSpinLockLock(volatile OSSpinLock *);
void OSSpinLockUnlock(volatile OSSpinLock *);

/* The lists. The last argument is where in an element the list may keep its
 * pointer to the next. */
void OSAtomicEnqueue(OSQueueHead *, void *, size_t);
void *OSAtomicDequeue(OSQueueHead *, size_t);
void OSAtomicFifoEnqueue(OSFifoQueueHead *, void *, size_t);
void *OSAtomicFifoDequeue(OSFifoQueueHead *, size_t);

__END_DECLS

#endif
