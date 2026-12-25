/* Function-like macros of <Foundation/NSObjCRuntime.h>: what the compiler and
   Swift are told of a declaration, and arithmetic on any type. */
#ifndef _SYSROOT_MACROS_FOUNDATION_NSOBJCRUNTIME_H_
#define _SYSROOT_MACROS_FOUNDATION_NSOBJCRUNTIME_H_

/* Parameter F is a format for the arguments from A on (0 for a va_list);
   and parameter A is a format the result is one for too. */
#define NS_FORMAT_FUNCTION(F, A) __attribute__((format(__NSString__, F, A)))
#define NS_FORMAT_ARGUMENT(A) __attribute__((format_arg(A)))

/* Availability as written before API_AVAILABLE: versions with an underscore
   for the dot, macOS first and iOS second, then an optional message. */
#define NS_AVAILABLE(_mac, _ios) \
    __attribute__((availability(macos, introduced=_mac), availability(ios, introduced=_ios)))
#define NS_AVAILABLE_MAC(_mac) \
    __attribute__((availability(macos, introduced=_mac), availability(ios, unavailable)))
#define NS_AVAILABLE_IOS(_ios) \
    __attribute__((availability(macos, unavailable), availability(ios, introduced=_ios)))
#define NS_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, ...) \
    __attribute__((availability(macos, introduced=_macIntro, deprecated=_macDep, message="" __VA_ARGS__), \
                   availability(ios, introduced=_iosIntro, deprecated=_iosDep, message="" __VA_ARGS__)))
#define NS_DEPRECATED_MAC(_macIntro, _macDep, ...) \
    __attribute__((availability(macos, introduced=_macIntro, deprecated=_macDep, message="" __VA_ARGS__), \
                   availability(ios, unavailable)))
#define NS_DEPRECATED_IOS(_iosIntro, _iosDep, ...) \
    __attribute__((availability(macos, unavailable), \
                   availability(ios, introduced=_iosIntro, deprecated=_iosDep, message="" __VA_ARGS__)))
#define NS_AVAILABLE_IPHONE(_ios) NS_AVAILABLE_IOS(_ios)
#define NS_DEPRECATED_IPHONE(_iosIntro, _iosDep) NS_DEPRECATED_IOS(_iosIntro, _iosDep)

/* The same, for an enumerator. */
#define NS_ENUM_AVAILABLE(_mac, _ios) NS_AVAILABLE(_mac, _ios)
#define NS_ENUM_AVAILABLE_MAC(_mac) NS_AVAILABLE_MAC(_mac)
#define NS_ENUM_AVAILABLE_IOS(_ios) NS_AVAILABLE_IOS(_ios)
#define NS_ENUM_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, ...) \
    NS_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, __VA_ARGS__)
#define NS_ENUM_DEPRECATED_MAC(_macIntro, _macDep, ...) NS_DEPRECATED_MAC(_macIntro, _macDep, __VA_ARGS__)
#define NS_ENUM_DEPRECATED_IOS(_iosIntro, _iosDep, ...) NS_DEPRECATED_IOS(_iosIntro, _iosDep, __VA_ARGS__)

/* Not for app extensions, on both systems or on one. */
#define NS_EXTENSION_UNAVAILABLE(_msg) \
    NS_EXTENSION_UNAVAILABLE_MAC(_msg) NS_EXTENSION_UNAVAILABLE_IOS(_msg)
#define NS_EXTENSION_UNAVAILABLE_MAC(_msg) \
    __attribute__((availability(macos_app_extension, unavailable, message=_msg)))
#define NS_EXTENSION_UNAVAILABLE_IOS(_msg) \
    __attribute__((availability(ios_app_extension, unavailable, message=_msg)))

#define NS_DEPRECATED_WITH_REPLACEMENT_MAC(_rep, _macIntroduced, _macDeprecated) \
    __attribute__((availability(macos, introduced=_macIntroduced, deprecated=_macDeprecated, replacement=_rep), \
                   availability(ios, unavailable)))

/* The same, for a class, which the library exports. */
#define NS_CLASS_AVAILABLE(_mac, _ios) __attribute__((visibility("default"))) NS_AVAILABLE(_mac, _ios)
#define NS_CLASS_AVAILABLE_MAC(_mac) __attribute__((visibility("default"))) NS_AVAILABLE_MAC(_mac)
#define NS_CLASS_AVAILABLE_IOS(_ios) __attribute__((visibility("default"))) NS_AVAILABLE_IOS(_ios)
#define NS_CLASS_DEPRECATED(_mac, _macDep, _ios, _iosDep, ...) \
    __attribute__((visibility("default"))) NS_DEPRECATED(_mac, _macDep, _ios, _iosDep, __VA_ARGS__)
#define NS_CLASS_DEPRECATED_MAC(_macIntro, _macDep, ...) \
    __attribute__((visibility("default"))) NS_DEPRECATED_MAC(_macIntro, _macDep, __VA_ARGS__)
#define NS_CLASS_DEPRECATED_IOS(_iosIntro, _iosDep, ...) \
    __attribute__((visibility("default"))) NS_DEPRECATED_IOS(_iosIntro, _iosDep, __VA_ARGS__)

/* Enumerations, as CoreFoundation's; an error enumeration's codes are
   NSIntegers. */
#define NS_ENUM(...) CF_ENUM(__VA_ARGS__)
#define NS_CLOSED_ENUM(_type, _name) CF_CLOSED_ENUM(_type, _name)
#define NS_OPTIONS(_type, _name) CF_OPTIONS(_type, _name)
#define __sysroot_ns_error_enum_named(domain, name) \
    __sysroot_cf_enum(__attribute__((ns_error_domain(domain))), NSInteger, name)
#define __sysroot_ns_error_enum_anonymous(domain) enum __attribute__((ns_error_domain(domain))) : NSInteger
#define NS_ERROR_ENUM(...) \
    __sysroot_cf_enum_pick(__VA_ARGS__, __sysroot_ns_error_enum_named, __sysroot_ns_error_enum_anonymous, )(__VA_ARGS__)

/* The declaration's name in Swift, or that it has none. */
#define NS_SWIFT_NAME(_name) __attribute__((swift_name(#_name)))
#define NS_SWIFT_UNAVAILABLE(_msg) __attribute__((availability(swift, unavailable, message=_msg)))

/* How Swift imports a method as an async one: which parameter is the
   completion block, counted from 1; the name; and which of the block's
   parameters says, by being true or false, that the method failed. */
#define NS_SWIFT_ASYNC(COMPLETION_BLOCK_INDEX) \
    __attribute__((swift_async(not_swift_private, COMPLETION_BLOCK_INDEX)))
#define NS_REFINED_FOR_SWIFT_ASYNC(COMPLETION_BLOCK_INDEX) \
    __attribute__((swift_async(swift_private, COMPLETION_BLOCK_INDEX)))
#define NS_SWIFT_ASYNC_NAME(NAME) __attribute__((swift_async_name(#NAME)))
#define NS_SWIFT_ASYNC_THROWS_ON_TRUE(TRUE_PARAMETER_INDEX) \
    __attribute__((swift_async_error(nonzero_argument, TRUE_PARAMETER_INDEX)))
#define NS_SWIFT_ASYNC_THROWS_ON_FALSE(FALSE_PARAMETER_INDEX) \
    __attribute__((swift_async_error(zero_argument, FALSE_PARAMETER_INDEX)))
#define NS_SWIFT_UNAVAILABLE_FROM_ASYNC(msg) \
    __attribute__((swift_attr("@_unavailableFromAsync(message: \"" msg "\")")))

/* Between BEGIN and END the declarations are audited for what the one or two
   arguments name (nullability, sendability). */
#define __sysroot_ns_audit(edge, one, two, which, ...) which(edge, one, two)
#define __sysroot_ns_audit_one(edge, one, two) __NS_HEADER_AUDIT_##edge##_##one
#define __sysroot_ns_audit_two(edge, one, two) \
    __NS_HEADER_AUDIT_##edge##_##one __NS_HEADER_AUDIT_##edge##_##two
#define NS_HEADER_AUDIT_BEGIN(...) \
    __sysroot_ns_audit(BEGIN, __VA_ARGS__, __sysroot_ns_audit_two, __sysroot_ns_audit_one, )
#define NS_HEADER_AUDIT_END(...) \
    __sysroot_ns_audit(END, __VA_ARGS__, __sysroot_ns_audit_two, __sysroot_ns_audit_one, )

/* Whether the Foundation overlay Swift reads this for is at least this
   recent. */
#if defined(__swift__)
#define FOUNDATION_SWIFT_SDK_EPOCH_AT_LEAST(__epoch__) (SWIFT_SDK_OVERLAY_FOUNDATION_EPOCH >= __epoch__)
#else
#define FOUNDATION_SWIFT_SDK_EPOCH_AT_LEAST(__epoch__) 1
#endif

/* The least, the greatest and the absolute value, each argument evaluated
   once. The variables have numbers of their own, so that one use can be
   an argument of another. */
#define __sysroot_ns_glue(a, b) a##b
#define __sysroot_ns_pick(A, B, relation, n) __extension__({ \
    __typeof__(A) __sysroot_ns_glue(__sysroot_a, n) = (A); \
    __typeof__(B) __sysroot_ns_glue(__sysroot_b, n) = (B); \
    __sysroot_ns_glue(__sysroot_a, n) relation __sysroot_ns_glue(__sysroot_b, n) \
        ? __sysroot_ns_glue(__sysroot_a, n) : __sysroot_ns_glue(__sysroot_b, n); \
})
#define __sysroot_ns_magnitude(A, n) __extension__({ \
    __typeof__(A) __sysroot_ns_glue(__sysroot_a, n) = (A); \
    __sysroot_ns_glue(__sysroot_a, n) < 0 \
        ? -__sysroot_ns_glue(__sysroot_a, n) : __sysroot_ns_glue(__sysroot_a, n); \
})
#if !defined(MIN)
#define MIN(A, B) __sysroot_ns_pick(A, B, <, __COUNTER__)
#endif
#if !defined(MAX)
#define MAX(A, B) __sysroot_ns_pick(A, B, >, __COUNTER__)
#endif
#if !defined(ABS)
#define ABS(A) __sysroot_ns_magnitude(A, __COUNTER__)
#endif

#endif
