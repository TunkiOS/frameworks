/* fd_set and the operations on it, for <sys/select.h>, <sys/time.h> and
 * <sys/types.h>. One bit for each descriptor, from the lowest bit of the
 * first word up. See select(2). */
#ifndef _SYSROOT_FDSET_H
#define _SYSROOT_FDSET_H

#include <_darwin/types.h>

/* A program may ask for a larger set before the first include. */
#ifndef FD_SETSIZE
#define FD_SETSIZE 1024
#endif

typedef struct fd_set {
    __int32_t fds_bits[(FD_SETSIZE + 31) / 32];
} fd_set;

__BEGIN_DECLS

/* The system's own judgment: 0 if the set has no room for the descriptor. It
 * is not in every macOS that programs run on. */
extern int __darwin_check_fd_set_overflow(int descriptor, const void *set, int unlimited) __attribute__((__weak_import__));

/* The word of a set that has a descriptor's bit, or null for a descriptor
 * that is never written and never in the set.
 * QUIRK: past FD_SETSIZE, macOS refuses a descriptor if the set is on the
 * stack, and otherwise takes the set to be as long as it needs to be, since
 * programs allocate longer ones. _DARWIN_UNLIMITED_SELECT, for which see
 * select(2), allows it anywhere. Observed on macOS 27.0; Sysroot/Tests/libc.c. */
static __inline__ __attribute__((__always_inline__))
__int32_t *_sysroot_fd_word(int descriptor, const fd_set *set)
{
#ifdef _DARWIN_UNLIMITED_SELECT
    const int unlimited = 1;
#else
    const int unlimited = 0;
#endif
    int room = descriptor >= 0;
    if (descriptor >= FD_SETSIZE && !unlimited)
        room = &__darwin_check_fd_set_overflow && __darwin_check_fd_set_overflow(descriptor, set, unlimited);
    return room ? (__int32_t *)set->fds_bits + descriptor / 32 : (__int32_t *)0;
}

static __inline__ __attribute__((__always_inline__))
void _sysroot_fd_change(int descriptor, fd_set *set, int member)
{
    __int32_t *word = _sysroot_fd_word(descriptor, set);
    const __uint32_t bit = (__uint32_t)1 << (descriptor & 31);
    if (word)
        *word = (__int32_t)(member ? (__uint32_t)*word | bit : (__uint32_t)*word & ~bit);
}

static __inline__ __attribute__((__always_inline__))
int _sysroot_fd_member(int descriptor, const fd_set *set)
{
    const __int32_t *word = _sysroot_fd_word(descriptor, set);
    return word ? (int)((__uint32_t)*word >> (descriptor & 31) & 1) : 0;
}

__END_DECLS

#define FD_SET(fd, set) _sysroot_fd_change((fd), (set), 1)
#define FD_CLR(fd, set) _sysroot_fd_change((fd), (set), 0)
#define FD_ISSET(fd, set) _sysroot_fd_member((fd), (set))
#define FD_ZERO(set) ((void)__builtin_memset((set), 0, sizeof(fd_set)))
#define FD_COPY(from, to) ((void)__builtin_memmove((to), (from), sizeof(fd_set)))

#endif
