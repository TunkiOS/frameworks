// C entry points that Combine's Swift sources call for locks, identifiers
// and the debugger break, declared in include/COpenCombineHelpers.h.

#include "../include/COpenCombineHelpers.h"

#include <os/lock.h>
#include <pthread.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdlib.h>

static _Atomic uint64_t identifierCounter;

uint64_t opencombine_next_combine_identifier(void) {
    return atomic_fetch_add(&identifierCounter, 1);
}

OpenCombineUnfairLock opencombine_unfair_lock_alloc(void) {
    os_unfair_lock *storage = malloc(sizeof *storage);
    if (storage == NULL) abort();
    *storage = OS_UNFAIR_LOCK_INIT;
    return (OpenCombineUnfairLock){ storage };
}

void opencombine_unfair_lock_lock(OpenCombineUnfairLock lock) {
    os_unfair_lock_lock(lock.opaque);
}

void opencombine_unfair_lock_unlock(OpenCombineUnfairLock lock) {
    os_unfair_lock_unlock(lock.opaque);
}

void opencombine_unfair_lock_assert_owner(OpenCombineUnfairLock lock) {
    os_unfair_lock_assert_owner(lock.opaque);
}

void opencombine_unfair_lock_dealloc(OpenCombineUnfairLock lock) {
    free(lock.opaque);
}

OpenCombineUnfairRecursiveLock opencombine_unfair_recursive_lock_alloc(void) {
    pthread_mutex_t *storage = malloc(sizeof *storage);
    if (storage == NULL) abort();
    pthread_mutexattr_t attributes;
    if (pthread_mutexattr_init(&attributes) != 0) abort();
    if (pthread_mutexattr_settype(&attributes, PTHREAD_MUTEX_RECURSIVE) != 0) abort();
    if (pthread_mutex_init(storage, &attributes) != 0) abort();
    pthread_mutexattr_destroy(&attributes);
    return (OpenCombineUnfairRecursiveLock){ storage };
}

void opencombine_unfair_recursive_lock_lock(OpenCombineUnfairRecursiveLock lock) {
    if (pthread_mutex_lock(lock.opaque) != 0) abort();
}

void opencombine_unfair_recursive_lock_unlock(OpenCombineUnfairRecursiveLock lock) {
    if (pthread_mutex_unlock(lock.opaque) != 0) abort();
}

void opencombine_unfair_recursive_lock_dealloc(OpenCombineUnfairRecursiveLock lock) {
    pthread_mutex_destroy(lock.opaque);
    free(lock.opaque);
}

void opencombine_stop_in_debugger(void) {
    raise(SIGTRAP);
}
