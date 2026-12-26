/* Threads and what they share. POSIX <pthread.h>; see pthread(3) and the
 * pages it lists. */
#ifndef _SYSROOT_PTHREAD_PTHREAD_H
#define _SYSROOT_PTHREAD_PTHREAD_H

#include <_darwin/pthread.h>
#include <_darwin/timespec.h>
#include <pthread/qos.h>
#include <sched.h>
#include <time.h>

typedef __darwin_mach_port_t mach_port_t;
typedef __darwin_sigset_t sigset_t;
typedef __darwin_size_t size_t;

#pragma clang assume_nonnull begin

/* Objects that need no call to set them up: the signature says what kind
 * each one is, and the library fills in the rest on first use. */
#define _SYSROOT_PTHREAD_FRESH(signature) { signature, { 0 } }
#define PTHREAD_MUTEX_INITIALIZER _SYSROOT_PTHREAD_FRESH(0x32aaaba7)
#define PTHREAD_ERRORCHECK_MUTEX_INITIALIZER _SYSROOT_PTHREAD_FRESH(0x32aaaba1)
#define PTHREAD_RECURSIVE_MUTEX_INITIALIZER _SYSROOT_PTHREAD_FRESH(0x32aaaba2)
#define PTHREAD_COND_INITIALIZER _SYSROOT_PTHREAD_FRESH(0x3cb0b1bb)
#define PTHREAD_RWLOCK_INITIALIZER _SYSROOT_PTHREAD_FRESH(0x2da8b3b4)
#define PTHREAD_ONCE_INIT _SYSROOT_PTHREAD_FRESH(0x30b1bcba)

/* Attributes of a thread. */
#define PTHREAD_CREATE_JOINABLE 1
#define PTHREAD_CREATE_DETACHED 2
#define PTHREAD_INHERIT_SCHED 1
#define PTHREAD_EXPLICIT_SCHED 2
#define PTHREAD_SCOPE_SYSTEM 1
#define PTHREAD_SCOPE_PROCESS 2

/* Cancellation. */
#define PTHREAD_CANCEL_ENABLE 1
#define PTHREAD_CANCEL_DISABLE 0
#define PTHREAD_CANCEL_DEFERRED 2
#define PTHREAD_CANCEL_ASYNCHRONOUS 0
#define PTHREAD_CANCELED ((void *)1)

/* Attributes of a mutex. */
#define PTHREAD_MUTEX_NORMAL 0
#define PTHREAD_MUTEX_ERRORCHECK 1
#define PTHREAD_MUTEX_RECURSIVE 2
#define PTHREAD_MUTEX_DEFAULT PTHREAD_MUTEX_NORMAL
#define PTHREAD_PRIO_NONE 0
#define PTHREAD_PRIO_INHERIT 1
#define PTHREAD_PRIO_PROTECT 2
#define PTHREAD_PROCESS_SHARED 1
#define PTHREAD_PROCESS_PRIVATE 2

__BEGIN_DECLS

/* Threads. */
int pthread_create(pthread_t _Nullable *_Nonnull _SYSROOT_RESTRICT, const pthread_attr_t *_Nullable _SYSROOT_RESTRICT,
                   void *_Nullable (*_Nonnull)(void *_Nullable), void *_Nullable _SYSROOT_RESTRICT);
void pthread_exit(void *_Nullable) __dead2;
int pthread_join(pthread_t, void *_Nullable *_Nullable);
int pthread_detach(pthread_t);
pthread_t pthread_self(void);
int pthread_equal(pthread_t _Nullable, pthread_t _Nullable);
int pthread_once(pthread_once_t *, void (*_Nonnull)(void));
int pthread_atfork(void (*_Nullable)(void), void (*_Nullable)(void), void (*_Nullable)(void));
int pthread_getconcurrency(void);
int pthread_setconcurrency(int);
int pthread_getschedparam(pthread_t, int *_Nullable _SYSROOT_RESTRICT,
                          struct sched_param *_Nullable _SYSROOT_RESTRICT);
int pthread_setschedparam(pthread_t, int, const struct sched_param *);

/* Asking one to end. */
int pthread_cancel(pthread_t);
int pthread_setcancelstate(int, int *_Nullable);
int pthread_setcanceltype(int, int *_Nullable);
void pthread_testcancel(void);

/* What a new thread is like. */
int pthread_attr_init(pthread_attr_t *);
int pthread_attr_destroy(pthread_attr_t *);
int pthread_attr_getdetachstate(const pthread_attr_t *, int *);
int pthread_attr_setdetachstate(pthread_attr_t *, int);
int pthread_attr_getguardsize(const pthread_attr_t *_SYSROOT_RESTRICT, size_t *_SYSROOT_RESTRICT);
int pthread_attr_setguardsize(pthread_attr_t *, size_t);
int pthread_attr_getinheritsched(const pthread_attr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_attr_setinheritsched(pthread_attr_t *, int);
int pthread_attr_getschedparam(const pthread_attr_t *_SYSROOT_RESTRICT, struct sched_param *_SYSROOT_RESTRICT);
int pthread_attr_setschedparam(pthread_attr_t *_SYSROOT_RESTRICT, const struct sched_param *_SYSROOT_RESTRICT);
int pthread_attr_getschedpolicy(const pthread_attr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_attr_setschedpolicy(pthread_attr_t *, int);
int pthread_attr_getscope(const pthread_attr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_attr_setscope(pthread_attr_t *, int);
int pthread_attr_getstack(const pthread_attr_t *_SYSROOT_RESTRICT, void *_Nullable *_Nonnull _SYSROOT_RESTRICT,
                          size_t *_SYSROOT_RESTRICT);
int pthread_attr_setstack(pthread_attr_t *, void *, size_t);
int pthread_attr_getstackaddr(const pthread_attr_t *_SYSROOT_RESTRICT, void *_Nullable *_Nonnull _SYSROOT_RESTRICT);
int pthread_attr_setstackaddr(pthread_attr_t *, void *);
int pthread_attr_getstacksize(const pthread_attr_t *_SYSROOT_RESTRICT, size_t *_SYSROOT_RESTRICT);
int pthread_attr_setstacksize(pthread_attr_t *, size_t);

/* Mutexes. */
int pthread_mutex_init(pthread_mutex_t *_SYSROOT_RESTRICT, const pthread_mutexattr_t *_Nullable _SYSROOT_RESTRICT);
int pthread_mutex_destroy(pthread_mutex_t *);
int pthread_mutex_lock(pthread_mutex_t *);
int pthread_mutex_trylock(pthread_mutex_t *);
int pthread_mutex_unlock(pthread_mutex_t *);
int pthread_mutex_getprioceiling(const pthread_mutex_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_mutex_setprioceiling(pthread_mutex_t *_SYSROOT_RESTRICT, int, int *_SYSROOT_RESTRICT);
int pthread_mutexattr_init(pthread_mutexattr_t *);
int pthread_mutexattr_destroy(pthread_mutexattr_t *);
int pthread_mutexattr_gettype(const pthread_mutexattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_mutexattr_settype(pthread_mutexattr_t *, int);
int pthread_mutexattr_getpshared(const pthread_mutexattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_mutexattr_setpshared(pthread_mutexattr_t *, int);
int pthread_mutexattr_getprotocol(const pthread_mutexattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_mutexattr_setprotocol(pthread_mutexattr_t *, int);
int pthread_mutexattr_getprioceiling(const pthread_mutexattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_mutexattr_setprioceiling(pthread_mutexattr_t *, int);

/* Condition variables. */
int pthread_cond_init(pthread_cond_t *_SYSROOT_RESTRICT, const pthread_condattr_t *_Nullable _SYSROOT_RESTRICT);
int pthread_cond_destroy(pthread_cond_t *);
int pthread_cond_signal(pthread_cond_t *);
int pthread_cond_broadcast(pthread_cond_t *);
int pthread_cond_wait(pthread_cond_t *_SYSROOT_RESTRICT, pthread_mutex_t *_SYSROOT_RESTRICT);
int pthread_cond_timedwait(pthread_cond_t *_SYSROOT_RESTRICT, pthread_mutex_t *_SYSROOT_RESTRICT,
                           const struct timespec *_Nullable _SYSROOT_RESTRICT);
int pthread_condattr_init(pthread_condattr_t *);
int pthread_condattr_destroy(pthread_condattr_t *);
int pthread_condattr_getpshared(const pthread_condattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_condattr_setpshared(pthread_condattr_t *, int);

/* Locks for one writer or many readers. */
int pthread_rwlock_init(pthread_rwlock_t *_SYSROOT_RESTRICT, const pthread_rwlockattr_t *_Nullable _SYSROOT_RESTRICT);
int pthread_rwlock_destroy(pthread_rwlock_t *);
int pthread_rwlock_rdlock(pthread_rwlock_t *);
int pthread_rwlock_tryrdlock(pthread_rwlock_t *);
int pthread_rwlock_wrlock(pthread_rwlock_t *);
int pthread_rwlock_trywrlock(pthread_rwlock_t *);
int pthread_rwlock_unlock(pthread_rwlock_t *);
int pthread_rwlockattr_init(pthread_rwlockattr_t *);
int pthread_rwlockattr_destroy(pthread_rwlockattr_t *);
int pthread_rwlockattr_getpshared(const pthread_rwlockattr_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);
int pthread_rwlockattr_setpshared(pthread_rwlockattr_t *, int);

/* A value for each thread. */
int pthread_key_create(pthread_key_t *, void (*_Nullable)(void *));
int pthread_key_delete(pthread_key_t);
void *_Nullable pthread_getspecific(pthread_key_t);
int pthread_setspecific(pthread_key_t, const void *_Nullable);

/* The system's own: names, stacks, identifiers and waiting. */
int pthread_getname_np(pthread_t, char *, size_t);
int pthread_setname_np(const char *);
int pthread_main_np(void);
int pthread_is_threaded_np(void);
int pthread_threadid_np(pthread_t _Nullable, __uint64_t *_Nullable);
size_t pthread_get_stacksize_np(pthread_t);
void *pthread_get_stackaddr_np(pthread_t);
int pthread_cpu_number_np(size_t *);
mach_port_t pthread_mach_thread_np(pthread_t);
pthread_t _Nullable pthread_from_mach_thread_np(mach_port_t);
int pthread_create_suspended_np(pthread_t _Nullable *_Nonnull, const pthread_attr_t *_Nullable,
                                void *_Nullable (*_Nonnull)(void *_Nullable), void *_Nullable);
void pthread_yield_np(void);
int pthread_cond_signal_thread_np(pthread_cond_t *, pthread_t _Nullable);
int pthread_cond_timedwait_relative_np(pthread_cond_t *, pthread_mutex_t *, const struct timespec *_Nullable);
void pthread_jit_write_protect_np(int);
int pthread_jit_write_protect_supported_np(void);

/* Signals, which <signal.h> also declares. */
int pthread_kill(pthread_t, int);
int pthread_sigmask(int, const sigset_t *_Nullable, sigset_t *_Nullable);

__END_DECLS

/*
 * A handler runs if the thread is canceled or exits between the two, which
 * must stand in the same block. Each is a record on the stack, linked into
 * the list that the thread's structure holds.
 */
#define pthread_cleanup_push(handler, argument) \
    { \
        pthread_t _sysroot_thread = pthread_self(); \
        struct __darwin_pthread_handler_rec _sysroot_cleanup = { \
            (handler), (argument), _sysroot_thread->__cleanup_stack \
        }; \
        _sysroot_thread->__cleanup_stack = &_sysroot_cleanup;
#define pthread_cleanup_pop(run) \
        _sysroot_thread->__cleanup_stack = _sysroot_cleanup.__next; \
        if (run) \
            _sysroot_cleanup.__routine(_sysroot_cleanup.__arg); \
    }

#pragma clang assume_nonnull end

#endif
