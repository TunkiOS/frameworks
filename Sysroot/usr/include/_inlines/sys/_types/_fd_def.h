/* Inline functions of <sys/_types/_fd_def.h>: one bit per descriptor in
 * the words of an fd_set. */
#ifndef _SYSROOT_INLINES_SYS__TYPES__FD_DEF_H_
#define _SYSROOT_INLINES_SYS__TYPES__FD_DEF_H_

/* Whether descriptor _a may be used with the set at _b. The manual of
 * select leaves descriptors outside 0..FD_SETSIZE-1 undefined, and a
 * program may size its sets itself: only a negative one is refused here. */
__header_always_inline int
__darwin_check_fd_set(int _a, const void *_b)
{
    (void)_b;
    return _a >= 0;
}

/* Nonzero when _fd is in the set. */
__header_always_inline int
__darwin_fd_isset(int _fd, const struct fd_set *_p)
{
    if (!__darwin_check_fd_set(_fd, (const void *)_p))
        return 0;
    return (_p->fds_bits[(unsigned int)_fd / __DARWIN_NFDBITS]
        >> ((unsigned int)_fd % __DARWIN_NFDBITS)) & 1;
}

/* Put _fd in the set. */
__header_always_inline void
__darwin_fd_set(int _fd, struct fd_set *const _p)
{
    if (__darwin_check_fd_set(_fd, (const void *)_p))
        _p->fds_bits[(unsigned int)_fd / __DARWIN_NFDBITS] |=
            (__int32_t)(1U << ((unsigned int)_fd % __DARWIN_NFDBITS));
}

/* Take _fd out of the set. */
__header_always_inline void
__darwin_fd_clr(int _fd, struct fd_set *const _p)
{
    if (__darwin_check_fd_set(_fd, (const void *)_p))
        _p->fds_bits[(unsigned int)_fd / __DARWIN_NFDBITS] &=
            (__int32_t)~(1U << ((unsigned int)_fd % __DARWIN_NFDBITS));
}

#endif
