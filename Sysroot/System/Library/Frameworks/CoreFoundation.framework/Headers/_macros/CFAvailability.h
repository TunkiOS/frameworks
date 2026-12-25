/* Function-like macros of <CoreFoundation/CFAvailability.h>: availability, and how
   enumerations are declared for C and for Swift. */
#ifndef _SYSROOT_MACROS_COREFOUNDATION_CFAVAILABILITY_H_
#define _SYSROOT_MACROS_COREFOUNDATION_CFAVAILABILITY_H_

/* Availability as written before API_AVAILABLE: versions with an underscore
   for the dot, macOS first and iOS second, then an optional message. */
#define CF_AVAILABLE(_mac, _ios) \
    __attribute__((availability(macos, introduced=_mac), availability(ios, introduced=_ios)))
#define CF_AVAILABLE_MAC(_mac) \
    __attribute__((availability(macos, introduced=_mac), availability(ios, unavailable)))
#define CF_AVAILABLE_IOS(_ios) \
    __attribute__((availability(macos, unavailable), availability(ios, introduced=_ios)))
#define CF_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, ...) \
    __attribute__((availability(macos, introduced=_macIntro, deprecated=_macDep, message="" __VA_ARGS__), \
                   availability(ios, introduced=_iosIntro, deprecated=_iosDep, message="" __VA_ARGS__)))
#define CF_DEPRECATED_MAC(_macIntro, _macDep, ...) \
    __attribute__((availability(macos, introduced=_macIntro, deprecated=_macDep, message="" __VA_ARGS__), \
                   availability(ios, unavailable)))
#define CF_DEPRECATED_IOS(_iosIntro, _iosDep, ...) \
    __attribute__((availability(macos, unavailable), \
                   availability(ios, introduced=_iosIntro, deprecated=_iosDep, message="" __VA_ARGS__)))
#define CF_AVAILABLE_IPHONE(_ios) CF_AVAILABLE_IOS(_ios)
#define CF_DEPRECATED_IPHONE(_iosIntro, _iosDep) CF_DEPRECATED_IOS(_iosIntro, _iosDep)

/* The same, for an enumerator. */
#define CF_ENUM_AVAILABLE(_mac, _ios) CF_AVAILABLE(_mac, _ios)
#define CF_ENUM_AVAILABLE_MAC(_mac) CF_AVAILABLE_MAC(_mac)
#define CF_ENUM_AVAILABLE_IOS(_ios) CF_AVAILABLE_IOS(_ios)
#define CF_ENUM_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, ...) \
    CF_DEPRECATED(_macIntro, _macDep, _iosIntro, _iosDep, __VA_ARGS__)
#define CF_ENUM_DEPRECATED_MAC(_macIntro, _macDep, ...) CF_DEPRECATED_MAC(_macIntro, _macDep, __VA_ARGS__)
#define CF_ENUM_DEPRECATED_IOS(_iosIntro, _iosDep, ...) CF_DEPRECATED_IOS(_iosIntro, _iosDep, __VA_ARGS__)

/* Not for app extensions, on both systems or on one. */
#define CF_EXTENSION_UNAVAILABLE(_msg) \
    CF_EXTENSION_UNAVAILABLE_MAC(_msg) CF_EXTENSION_UNAVAILABLE_IOS(_msg)
#define CF_EXTENSION_UNAVAILABLE_MAC(_msg) \
    __attribute__((availability(macos_app_extension, unavailable, message=_msg)))
#define CF_EXTENSION_UNAVAILABLE_IOS(_msg) \
    __attribute__((availability(ios_app_extension, unavailable, message=_msg)))

/* Not visible to Swift. */
#define CF_SWIFT_UNAVAILABLE(_msg) __attribute__((availability(swift, unavailable, message=_msg)))

/* typedef CF_ENUM(type, name) { ... }; declares name as an enumeration
   stored in type; CF_ENUM(type) { ... }; gives constants no name of their
   own. CF_CLOSED_ENUM's will never have more cases, and CF_OPTIONS' are
   bits that combine. */
#if __has_feature(objc_fixed_enum) || (defined(__cplusplus) && __cplusplus >= 201103L)
#define __sysroot_cf_enum(attributes, type, name) \
    enum attributes name : type name; \
    enum name : type
#define __sysroot_cf_enum_anonymous(type) enum __CF_ENUM_ATTRIBUTES : type
#else
/* C before C23 cannot say what an enumeration is stored in: name is the
   type, and the constants are apart. */
#define __sysroot_cf_enum(attributes, type, name) \
    type name; \
    enum
#define __sysroot_cf_enum_anonymous(type) enum
#endif
#define __sysroot_cf_enum_pick(one, two, which, ...) which
#define __sysroot_cf_enum_named(type, name) __sysroot_cf_enum(__CF_ENUM_ATTRIBUTES, type, name)
#define CF_ENUM(...) \
    __sysroot_cf_enum_pick(__VA_ARGS__, __sysroot_cf_enum_named, __sysroot_cf_enum_anonymous, )(__VA_ARGS__)
#define CF_CLOSED_ENUM(_type, _name) __sysroot_cf_enum(__CF_CLOSED_ENUM_ATTRIBUTES, _type, _name)
#if defined(__cplusplus)
/* Combining flags gives an integer in C++, which an enumeration would not
   take back. */
#define CF_OPTIONS(_type, _name) \
    __attribute__((availability(swift, unavailable))) _type _name; \
    enum __CF_OPTIONS_ATTRIBUTES : _name
#else
#define CF_OPTIONS(_type, _name) __sysroot_cf_enum(__CF_OPTIONS_ATTRIBUTES, _type, _name)
#endif

/* An enumeration of the error codes of an error domain. */
#define __sysroot_cf_error_enum_named(domain, name) \
    __sysroot_cf_enum(__attribute__((ns_error_domain(domain))), CFIndex, name)
#define __sysroot_cf_error_enum_anonymous(domain) enum __attribute__((ns_error_domain(domain))) : CFIndex
#define CF_ERROR_ENUM(...) \
    __sysroot_cf_enum_pick(__VA_ARGS__, __sysroot_cf_error_enum_named, __sysroot_cf_error_enum_anonymous, )(__VA_ARGS__)

#endif
