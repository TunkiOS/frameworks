/* What every Foundation header is built on: the macros that declare
 * enumerations, Swift names and ownership, and the functions that turn
 * classes and selectors into strings. See "Objective-C Runtime Utilities"
 * and "Designating Nullability in Objective-C APIs" in Apple's
 * documentation; the macros are attributes of clang's. */
#ifndef _SYSROOT_NS_OBJCRUNTIME_H
#define _SYSROOT_NS_OBJCRUNTIME_H

#include <CoreFoundation/CFAvailability.h>
#include <TargetConditionals.h>
#include <objc/NSObjCRuntime.h>
#include <stdarg.h>
#include <stdint.h>

/* Linkage. */
#ifdef __cplusplus
#define FOUNDATION_EXTERN extern "C"
#else
#define FOUNDATION_EXTERN extern
#endif
#define FOUNDATION_EXPORT FOUNDATION_EXTERN
#define FOUNDATION_IMPORT FOUNDATION_EXTERN
#define FOUNDATION_STATIC_INLINE static __inline__
#define FOUNDATION_EXTERN_INLINE extern __inline__
#define NS_INLINE static __inline__ __attribute__((__always_inline__))

/* Enumerations: one of the values, with or without more to come, any
 * number of them, and the codes of an error domain. */
#define NS_ENUM(...) CF_ENUM(__VA_ARGS__)
#define NS_CLOSED_ENUM(integer, name) CF_CLOSED_ENUM(integer, name)
#define NS_OPTIONS(integer, name) CF_OPTIONS(integer, name)
#define NS_ERROR_ENUM(domain, ...) \
    _SYSROOT_CF_ENUM(__attribute__((__ns_error_domain__(domain))), NSInteger __VA_OPT__(, ) __VA_ARGS__)

/* A typedef whose constants Swift gathers in a type of their own. */
#define NS_TYPED_ENUM CF_TYPED_ENUM
#define NS_TYPED_EXTENSIBLE_ENUM CF_TYPED_EXTENSIBLE_ENUM
#define NS_STRING_ENUM NS_TYPED_ENUM
#define NS_EXTENSIBLE_STRING_ENUM NS_TYPED_EXTENSIBLE_ENUM

/* What Swift calls a declaration, and what it makes of it. */
#define NS_SWIFT_NAME(name) CF_SWIFT_NAME(name)
/* The Swift type a class is seen as in a parameter or a result. */
#define _SYSROOT_SWIFT_BRIDGED(type) __attribute__((__swift_bridge__(type)))
#define NS_REFINED_FOR_SWIFT CF_REFINED_FOR_SWIFT
#define NS_SWIFT_UNAVAILABLE(why) CF_SWIFT_UNAVAILABLE(why)
#define NS_SWIFT_NOTHROW __attribute__((__swift_error__(none)))
#define NS_SWIFT_BRIDGED_TYPEDEF __attribute__((__swift_bridged_typedef__))
#define NS_SWIFT_UI_ACTOR __attribute__((__swift_attr__("@UIActor")))
#define NS_SWIFT_NONISOLATED __attribute__((__swift_attr__("nonisolated")))
/* Whether values may pass between threads. Swift's compiler defines the
 * condition when it takes these on types as well as on declarations. */
#ifdef __SWIFT_ATTR_SUPPORTS_SENDABLE_DECLS
#define NS_SWIFT_SENDABLE __attribute__((__swift_attr__("@Sendable")))
#define NS_SWIFT_NONSENDABLE __attribute__((__swift_attr__("@_nonSendable")))
#else
#define NS_SWIFT_SENDABLE
#define NS_SWIFT_NONSENDABLE
#endif

/* Completion handlers as Swift's async functions: another name, another
 * argument as the handler, how an error is told from a result, or none. */
#define NS_SWIFT_DISABLE_ASYNC __attribute__((__swift_async__(none)))
#define NS_SWIFT_ASYNC(position) __attribute__((__swift_async__(swift_private, position)))
#define NS_SWIFT_ASYNC_NAME(name) __attribute__((__swift_async_name__(#name)))
#define NS_SWIFT_ASYNC_THROWS_ON_FALSE(position) __attribute__((__swift_async_error__(zero_argument, position)))
#define NS_SWIFT_UNAVAILABLE_FROM_ASYNC(why) __attribute__((__swift_attr__("@_unavailableFromAsync(message: \"" why "\")")))

/* What the extension of an app may not use, with why. */
#define NS_EXTENSION_UNAVAILABLE(why) CF_EXTENSION_UNAVAILABLE(why)

/* Pointers: never null unless marked, and blocks not kept after the call. */
#define NS_ASSUME_NONNULL_BEGIN _Pragma("clang assume_nonnull begin")
#define NS_ASSUME_NONNULL_END _Pragma("clang assume_nonnull end")
#define NS_NOESCAPE __attribute__((__noescape__))

/* For a whole header that has been gone through: with "nullability" the same
 * as the pair above; with "sendability" too, its classes and structures are
 * not Sendable in Swift unless they say so. Each word becomes a pragma. */
#define NS_HEADER_AUDIT_BEGIN(...) _SYSROOT_NS_AUDIT(BEGIN, __VA_ARGS__, NONE, )
#define NS_HEADER_AUDIT_END(...) _SYSROOT_NS_AUDIT(END, __VA_ARGS__, NONE, )
#define _SYSROOT_NS_AUDIT(edge, first, second, ...) _SYSROOT_NS_AUDIT_##edge##_##first _SYSROOT_NS_AUDIT_##edge##_##second
#define _SYSROOT_NS_AUDIT_BEGIN_nullability NS_ASSUME_NONNULL_BEGIN
#define _SYSROOT_NS_AUDIT_END_nullability NS_ASSUME_NONNULL_END
#define _SYSROOT_NS_AUDIT_BEGIN_sendability \
    _Pragma("clang attribute push (__attribute__((swift_attr(\"@_nonSendable(_assumed)\"))), apply_to = any(objc_interface, record))")
#define _SYSROOT_NS_AUDIT_END_sendability _Pragma("clang attribute pop")
#define _SYSROOT_NS_AUDIT_BEGIN_NONE
#define _SYSROOT_NS_AUDIT_END_NONE

/* Since which macOS and iOS there is a declaration, and until which it was
 * the one to use, with versions written 10_2. _MAC is for what no iOS has. */
#define NS_AVAILABLE(mac, phone) CF_AVAILABLE(mac, phone)
#define NS_DEPRECATED(mac, macEnd, phone, phoneEnd, ...) CF_DEPRECATED(mac, macEnd, phone, phoneEnd, __VA_ARGS__)
#define NS_AVAILABLE_MAC(mac) \
    __attribute__((__availability__(macos, introduced = mac), __availability__(ios, unavailable)))
#define NS_DEPRECATED_MAC(mac, macEnd, ...) \
    __attribute__((__availability__(macos, introduced = mac, deprecated = macEnd, message = "" __VA_ARGS__), \
                   __availability__(ios, unavailable)))
/* The same for enumerations and their values, and for classes. */
#define NS_ENUM_AVAILABLE(mac, phone) NS_AVAILABLE(mac, phone)
#define NS_ENUM_AVAILABLE_MAC(mac) NS_AVAILABLE_MAC(mac)
#define NS_ENUM_DEPRECATED(mac, macEnd, phone, phoneEnd, ...) NS_DEPRECATED(mac, macEnd, phone, phoneEnd, __VA_ARGS__)
#define NS_ENUM_DEPRECATED_MAC(mac, macEnd, ...) NS_DEPRECATED_MAC(mac, macEnd, __VA_ARGS__)
#define NS_CLASS_AVAILABLE(mac, phone) __attribute__((__visibility__("default"))) NS_AVAILABLE(mac, phone)
#define NS_CLASS_AVAILABLE_MAC(mac) __attribute__((__visibility__("default"))) NS_AVAILABLE_MAC(mac)
#define NS_CLASS_DEPRECATED(mac, macEnd, phone, phoneEnd, ...) \
    __attribute__((__visibility__("default"))) NS_DEPRECATED(mac, macEnd, phone, phoneEnd, __VA_ARGS__)
/* Not for app extensions. */
#define NS_EXTENSION_UNAVAILABLE(why) \
    __attribute__((__availability__(macos_app_extension, unavailable, message = why), \
                   __availability__(ios_app_extension, unavailable, message = why)))

/* Who owns what a method returns or takes. */
#define NS_RETURNS_RETAINED __attribute__((__ns_returns_retained__))
#define NS_RETURNS_NOT_RETAINED __attribute__((__ns_returns_not_retained__))
#define NS_RETURNS_INNER_POINTER __attribute__((__objc_returns_inner_pointer__))
#define NS_RELEASES_ARGUMENT __attribute__((__ns_consumed__))
/* A method that may return another object, taking over its receiver. */
#define NS_REPLACES_RECEIVER __attribute__((__ns_consumes_self__)) NS_RETURNS_RETAINED
#define NS_VALID_UNTIL_END_OF_SCOPE __attribute__((__objc_precise_lifetime__))
#define NS_AUTOMATED_REFCOUNT_UNAVAILABLE OBJC_ARC_UNAVAILABLE
#define NS_AUTOMATED_REFCOUNT_WEAK_UNAVAILABLE __attribute__((__objc_arc_weak_reference_unavailable__))

/* Classes, protocols and methods. */
#define NS_ROOT_CLASS __attribute__((__objc_root_class__))
#define NS_REQUIRES_PROPERTY_DEFINITIONS __attribute__((__objc_requires_property_definitions__))
#define NS_PROTOCOL_REQUIRES_EXPLICIT_IMPLEMENTATION __attribute__((__objc_protocol_requires_explicit_implementation__))
#define NS_REQUIRES_SUPER __attribute__((__objc_requires_super__))
#define NS_DESIGNATED_INITIALIZER __attribute__((__objc_designated_initializer__))
#define NS_UNAVAILABLE __attribute__((__unavailable__))

/* Format strings, and results to be used. */
#define NS_FORMAT_FUNCTION(format, first) __attribute__((__format__(__NSString__, format, first)))
#define NS_FORMAT_ARGUMENT(format) __attribute__((__format_arg__(format)))
#define NS_WARN_UNUSED_RESULT __attribute__((__warn_unused_result__))
#define NS_REQUIRES_NIL_TERMINATION __attribute__((__sentinel__(0, 1)))

/* Atomic properties on macOS, which this sysroot is for. */
#define NS_NONATOMIC_IOSONLY atomic

@class NSString, Protocol;

NS_ASSUME_NONNULL_BEGIN

/* The version of the library, as a number that grows. */
FOUNDATION_EXPORT const double NSFoundationVersionNumber;

/* Names of selectors, classes and protocols, and what has a name. */
FOUNDATION_EXPORT NSString *NSStringFromSelector(SEL selector);
FOUNDATION_EXPORT SEL NSSelectorFromString(NSString *name);
FOUNDATION_EXPORT NSString *NSStringFromClass(Class type);
FOUNDATION_EXPORT Class _Nullable NSClassFromString(NSString *name);
FOUNDATION_EXPORT NSString *NSStringFromProtocol(Protocol *protocol);
FOUNDATION_EXPORT Protocol *_Nullable NSProtocolFromString(NSString *name);

/* The size and alignment of the first type in an @encode string, and where
 * the string goes on after it. */
FOUNDATION_EXPORT const char *NSGetSizeAndAlignment(const char *encoding, NSUInteger *_Nullable size,
                                                    NSUInteger *_Nullable alignment);

/* A line in the log and on standard error. */
FOUNDATION_EXPORT void NSLog(NSString *format, ...) NS_FORMAT_FUNCTION(1, 2) NS_SWIFT_UNAVAILABLE("call print, or Logger");
FOUNDATION_EXPORT void NSLogv(NSString *format, va_list arguments) NS_FORMAT_FUNCTION(1, 0);

/* Which of two values comes first, and a block that says so. */
typedef NS_CLOSED_ENUM(NSInteger, NSComparisonResult) {
    NSOrderedAscending = -1L,
    NSOrderedSame,
    NSOrderedDescending
} NS_SWIFT_NAME(ComparisonResult);
typedef NSComparisonResult (^NSComparator)(id left, id right) NS_SWIFT_NAME(Comparator);

/* How a collection is walked, and how it is sorted. */
typedef NS_OPTIONS(NSUInteger, NSEnumerationOptions) {
    NSEnumerationConcurrent = 1UL << 0,
    NSEnumerationReverse = 1UL << 1
};
typedef NS_OPTIONS(NSUInteger, NSSortOptions) {
    NSSortConcurrent = 1UL << 0,
    NSSortStable = 1UL << 4
};

/* How much work matters to the person waiting for it. The values are those
 * of <pthread/qos.h>. */
typedef NS_ENUM(NSInteger, NSQualityOfService) {
    NSQualityOfServiceUserInteractive = 0x21,
    NSQualityOfServiceUserInitiated = 0x19,
    NSQualityOfServiceUtility = 0x11,
    NSQualityOfServiceBackground = 0x09,
    /* None asked for: the system decides. */
    NSQualityOfServiceDefault = -1
} NS_SWIFT_NAME(QualityOfService);

/* The position a search gives when it finds nothing. */
static const NSInteger NSNotFound = NSIntegerMax;

NS_ASSUME_NONNULL_END

/* Smaller, larger and size without the sign, each argument evaluated once.
 * The number makes the variables' names differ from any in the arguments,
 * which may use these macros themselves. */
#define _SYSROOT_NAMED(name, number) _SYSROOT_NAMED_WITH(name, number)
#define _SYSROOT_NAMED_WITH(name, number) __sysroot_##name##_##number
#define _SYSROOT_LESSER(left, right, l, r) \
    __extension__({ __auto_type l = left; __auto_type r = right; l < r ? l : r; })
#define _SYSROOT_GREATER(left, right, l, r) \
    __extension__({ __auto_type l = left; __auto_type r = right; l < r ? r : l; })
#define _SYSROOT_UNSIGNED(value, v) __extension__({ __auto_type v = value; v < 0 ? -v : v; })
#ifndef MIN
#define MIN(a, b) _SYSROOT_LESSER((a), (b), _SYSROOT_NAMED(left, __COUNTER__), _SYSROOT_NAMED(right, __COUNTER__))
#endif
#ifndef MAX
#define MAX(a, b) _SYSROOT_GREATER((a), (b), _SYSROOT_NAMED(left, __COUNTER__), _SYSROOT_NAMED(right, __COUNTER__))
#endif
#ifndef ABS
#define ABS(a) _SYSROOT_UNSIGNED((a), _SYSROOT_NAMED(value, __COUNTER__))
#endif

#endif
