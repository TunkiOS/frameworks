/* Jumps out of nested calls: C11 7.13, setjmp(3). setjmp saves the signal
 * mask on Darwin and _setjmp does not; sigsetjmp does as it is told. */
#ifndef _SYSROOT_SETJMP_H
#define _SYSROOT_SETJMP_H

#include <sys/cdefs.h>

/* The registers a call preserves, and the signal mask. */
#if defined(__arm64__)
typedef int jmp_buf[48];
#elif defined(__x86_64__)
typedef int jmp_buf[37];
#else
#error "setjmp.h: no jmp_buf for this architecture"
#endif

/* The same, then whether the mask was saved. */
typedef int sigjmp_buf[sizeof(jmp_buf) / sizeof(int) + 1];

/* Swift cannot return twice from a call. */
#define _SYSROOT_NOT_IN_SWIFT __swift_unavailable("jumps skip Swift's cleanup")

__BEGIN_DECLS

int setjmp(jmp_buf place) _SYSROOT_NOT_IN_SWIFT;
void longjmp(jmp_buf place, int result) __dead2 _SYSROOT_NOT_IN_SWIFT;
int _setjmp(jmp_buf place) _SYSROOT_NOT_IN_SWIFT;
void _longjmp(jmp_buf place, int result) __dead2 _SYSROOT_NOT_IN_SWIFT;
int sigsetjmp(sigjmp_buf place, int save_mask) _SYSROOT_NOT_IN_SWIFT;
void siglongjmp(sigjmp_buf place, int result) __dead2 _SYSROOT_NOT_IN_SWIFT;

__END_DECLS

#endif
