/* Function-like macros of <sys/cdefs.h>: token helpers, attribute
 * shorthands and the macros that give a declaration its linker name. */
#ifndef _SYSROOT_MACROS_SYS_CDEFS_H_
#define _SYSROOT_MACROS_SYS_CDEFS_H_

/* A compiler without the C++ attribute test knows none of them. */
#ifndef __has_cpp_attribute
#define __has_cpp_attribute(x) 0
#endif

/* Prototype wrapper from pre-ANSI days: every compiler we serve has prototypes. */
#define __P(protos) protos

/* Paste two tokens; turn the argument's spelling into a string literal. */
#define __CONCAT(x, y) x ## y
#define __STRING(x) #x

/* Deprecation with a message, for declarations and for enumerators. */
#define __deprecated_msg(_msg) __attribute__((__deprecated__(_msg)))
#define __deprecated_enum_msg(_msg) __deprecated_msg(_msg)

/* Kernel programming interface marker: means nothing to user programs. */
#define __kpi_deprecated(_msg)

/* Hide a declaration from Swift, or from Swift's async contexts. */
#define __swift_unavailable(_msg) \
    __attribute__((__availability__(swift, unavailable, message = _msg)))
#define __swift_unavailable_from_async(_msg) \
    __attribute__((__swift_attr__("@_unavailableFromAsync(message: \"" _msg "\")")))

/* Format-string checking. The arguments are the 1-based positions of the
 * format and of the first variadic argument (0 for a va_list). */
#define __sysroot_format(kind, fmtarg, firstvararg) \
    __attribute__((__format__(kind, fmtarg, firstvararg)))
#define __printflike(fmtarg, firstvararg) __sysroot_format(__printf__, fmtarg, firstvararg)
#define __printf0like(fmtarg, firstvararg) __sysroot_format(__printf0__, fmtarg, firstvararg)
#define __scanflike(fmtarg, firstvararg) __sysroot_format(__scanf__, fmtarg, firstvararg)
#define __osloglike(fmtarg, firstvararg) __sysroot_format(__os_log__, fmtarg, firstvararg)

/* Identification strings kept in the object file. __FBSDID names another
 * system's revision and leaves nothing behind. */
#define __IDSTRING(name, string) __used static const char name[] = string
#define __COPYRIGHT(s) __IDSTRING(copyright, s)
#define __RCSID(s) __IDSTRING(rcsid, s)
#define __SCCSID(s) __IDSTRING(sccsid, s)
#define __PROJECT_VERSION(s) __IDSTRING(project_version, s)
#define __FBSDID(s)

/* Drop const, volatile or both from a pointer without a qualifier warning,
 * by way of an integer wide enough for an address. */
#define __sysroot_requalify(type, var) ((type)(__UINTPTR_TYPE__)(var))
#define __DECONST(type, var) __sysroot_requalify(type, (const void *)(var))
#define __DEVOLATILE(type, var) __sysroot_requalify(type, (volatile void *)(var))
#define __DEQUALIFY(type, var) __sysroot_requalify(type, (const volatile void *)(var))
#define __CAST_AWAY_QUALIFIER(variable, qualifier, type) __sysroot_requalify(type, variable)

/* Allocator results: which parameter gives the alignment, which the size. */
#define __alloc_align(n) __attribute__((__alloc_align__(n)))
#define __alloc_size(...) __attribute__((__alloc_size__(__VA_ARGS__)))

/* Linker names of symbol variants: an underscore, the function's name and
 * the suffixes of the variants this target selects. */
#define __sysroot_variant(sym, suffixes) __asm("_" __STRING(sym) suffixes)
#define __DARWIN_ALIAS(sym) __sysroot_variant(sym, __DARWIN_SUF_UNIX03)
#define __DARWIN_ALIAS_C(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_NON_CANCELABLE __DARWIN_SUF_UNIX03)
#define __DARWIN_ALIAS_I(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_64_BIT_INO_T __DARWIN_SUF_UNIX03)
#define __DARWIN_NOCANCEL(sym) __sysroot_variant(sym, __DARWIN_SUF_NON_CANCELABLE)
#define __DARWIN_INODE64(sym) __sysroot_variant(sym, __DARWIN_SUF_64_BIT_INO_T)
#define __DARWIN_1050(sym) __sysroot_variant(sym, __DARWIN_SUF_1050)
#define __DARWIN_1050ALIAS(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_1050 __DARWIN_SUF_UNIX03)
#define __DARWIN_1050ALIAS_C(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_1050 __DARWIN_SUF_NON_CANCELABLE __DARWIN_SUF_UNIX03)
#define __DARWIN_1050ALIAS_I(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_1050 __DARWIN_SUF_64_BIT_INO_T __DARWIN_SUF_UNIX03)
#define __DARWIN_1050INODE64(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_1050 __DARWIN_SUF_64_BIT_INO_T)
#define __DARWIN_EXTSN(sym) __sysroot_variant(sym, __DARWIN_SUF_EXTSN)
#define __DARWIN_EXTSN_C(sym) \
    __sysroot_variant(sym, __DARWIN_SUF_EXTSN __DARWIN_SUF_NON_CANCELABLE)

/* Keep x (a linker name, usually) only from a given system version on:
 * the first argument when building for macOS, the second for iOS. The
 * per-version macros are in <sys/_symbol_aliasing.h>. */
#if defined(__ENVIRONMENT_MAC_OS_X_VERSION_MIN_REQUIRED__)
#define __DARWIN_ALIAS_STARTING(_mac, _iphone, x) __DARWIN_ALIAS_STARTING_MAC_ ## _mac(x)
#elif defined(__ENVIRONMENT_IPHONE_OS_VERSION_MIN_REQUIRED__)
#define __DARWIN_ALIAS_STARTING(_mac, _iphone, x) __DARWIN_ALIAS_STARTING_IPHONE_ ## _iphone(x)
#else
#define __DARWIN_ALIAS_STARTING(_mac, _iphone, x) x
#endif

/* Deprecation that starts at one POSIX edition, named by its date
 * (200112L); <sys/_posix_availability.h> has one macro per edition. */
#define __POSIX_C_DEPRECATED(ver) ___POSIX_C_DEPRECATED_STARTING_ ## ver

/* Stop the optimizer from carrying memory contents across this point. */
#define __compiler_barrier() __asm__ __volatile__("" : : : "memory")

/* Enumerations with a fixed underlying type. The variadic part is the
 * braced enumerator list; plain ones may gain values later, closed ones
 * may not, and options are bit sets. */
#define __sysroot_enum(_name, _type, _marks, ...) \
    typedef enum _marks : _type __VA_ARGS__ _name
#define __enum_decl(_name, _type, ...) \
    __sysroot_enum(_name, _type, __enum_open, __VA_ARGS__)
#define __enum_closed_decl(_name, _type, ...) \
    __sysroot_enum(_name, _type, __enum_closed, __VA_ARGS__)
#define __options_decl(_name, _type, ...) \
    __sysroot_enum(_name, _type, __enum_open __enum_options, __VA_ARGS__)
#define __options_closed_decl(_name, _type, ...) \
    __sysroot_enum(_name, _type, __enum_closed __enum_options, __VA_ARGS__)

#endif
