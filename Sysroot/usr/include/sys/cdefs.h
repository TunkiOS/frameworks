/*
 * What the other headers use to declare things: linkage, attributes and the
 * linker names of functions that have more than one version. The compiler is
 * clang; nothing here is conditional on a feature-test macro, so every
 * header declares all it has.
 */
#ifndef _SYSROOT_SYS_CDEFS_H
#define _SYSROOT_SYS_CDEFS_H

/* C linkage in C++. */
#ifdef __cplusplus
#define __BEGIN_DECLS extern "C" {
#define __END_DECLS }
#else
#define __BEGIN_DECLS
#define __END_DECLS
#endif

/* "restrict" for the functions whose C++ declarations go without it. Others
 * keep __restrict, which clang has in both languages. */
#ifdef __cplusplus
#define _SYSROOT_RESTRICT
#else
#define _SYSROOT_RESTRICT __restrict
#endif

/* Joining and quoting. The arguments are not expanded first. */
#define __P(parameters) parameters
#define __CONCAT(left, right) left##right
#define __STRING(text) #text

/* Attributes. */
#define __dead2 __attribute__((__noreturn__))
#define __pure2 __attribute__((__const__))
#define __unused __attribute__((__unused__))
#define __used __attribute__((__used__))
#define __cold __attribute__((__cold__))
#define __result_use_check __attribute__((__warn_unused_result__))
#define __deprecated __attribute__((__deprecated__))
#define __deprecated_msg(text) __attribute__((__deprecated__(text)))
#define __unavailable __attribute__((__unavailable__))
#define __swift_unavailable(text) __attribute__((__availability__(swift, unavailable, message = text)))
#define __printflike(format, first) __attribute__((__format__(__printf__, format, first)))
#define __scanflike(format, first) __attribute__((__format__(__scanf__, format, first)))

/* All 64-bit programs get the UNIX 03 behaviour. See compat(5). */
#define __DARWIN_UNIX03 1

/*
 * Linker names. On x86_64 the C library kept its first version of some
 * functions and exports the current one with a suffix; a header names it by
 * writing one of these after the declaration. On arm64 only the current one
 * exists and its name is plain. _SYSROOT_EXTSN's suffix is on both.
 */
#ifdef __x86_64__
#define _SYSROOT_INODE64(name) __asm("_" #name "$INODE64")
#define _SYSROOT_1050(name) __asm("_" #name "$1050")
#else
#define _SYSROOT_INODE64(name)
#define _SYSROOT_1050(name)
#endif
#define _SYSROOT_EXTSN(name) __asm("_" #name "$DARWIN_EXTSN")

#endif
