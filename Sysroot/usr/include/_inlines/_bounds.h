/* The annotations of <_bounds.h> that take no argument, for a program built
 * with clang's -fbounds-safety: the generated header has them empty, as
 * they are without it. */
#ifndef _SYSROOT_INLINES__BOUNDS_H_
#define _SYSROOT_INLINES__BOUNDS_H_

#if __has_feature(bounds_safety)
#undef _LIBC_SINGLE
#undef _LIBC_UNSAFE_INDEXABLE
#undef _LIBC_CSTR
#undef _LIBC_NULL_TERMINATED
/* A pointer to one object, or one whose extent nobody checks. */
#define _LIBC_SINGLE __single
#define _LIBC_UNSAFE_INDEXABLE __unsafe_indexable
/* A pointer to elements that end with a zero one, as a C string does. */
#define _LIBC_CSTR __null_terminated
#define _LIBC_NULL_TERMINATED __null_terminated
#endif

#endif
