/* How Core Foundation, and frameworks above it, declare enumerations and
 * names for Swift. Each macro is an attribute of clang's; see "Attributes in
 * Clang" and "Grouping Related Objective-C Constants" in Apple's
 * documentation. */
#ifndef _SYSROOT_CF_AVAILABILITY_H
#define _SYSROOT_CF_AVAILABILITY_H

#include <TargetConditionals.h>
#include <Availability.h>
#include <os/availability.h>

/*
 * Enumerations over a given integer type. The name is optional:
 *
 *     typedef CF_ENUM(CFIndex, Name) { ... };
 *     CF_ENUM(CFIndex) { ... };
 *
 * With a name, the macro first finishes the typedef, naming an enumeration
 * not yet defined, and then opens the definition the braces belong to. In
 * C, which has had enumerations over a given type only since C23, the name
 * is the integer's and the enumeration has none.
 */
#if __has_feature(objc_fixed_enum) || __has_feature(cxx_strong_enums)
#define _SYSROOT_CF_ENUM(attributes, integer, ...) \
    enum attributes __VA_ARGS__ : integer __VA_OPT__(__VA_ARGS__; enum attributes __VA_ARGS__ : integer)
#else
#define _SYSROOT_CF_ENUM(attributes, integer, ...) __VA_OPT__(integer __VA_ARGS__;) enum attributes
#endif

/* One of the values, with more possibly to come. */
#define CF_ENUM(integer, ...) \
    _SYSROOT_CF_ENUM(__attribute__((__enum_extensibility__(open))), integer __VA_OPT__(, ) __VA_ARGS__)
/* One of the values, which are all there will be. */
#define CF_CLOSED_ENUM(integer, ...) \
    _SYSROOT_CF_ENUM(__attribute__((__enum_extensibility__(closed))), integer __VA_OPT__(, ) __VA_ARGS__)
/* Any number of the values, joined with |. In C++ the result of | is the
 * integer and would not convert back, so there the name is the integer's. */
#ifdef __cplusplus
#define CF_OPTIONS(integer, name) \
    integer name; enum __attribute__((__flag_enum__, __enum_extensibility__(open))) : integer
#else
#define CF_OPTIONS(integer, name) \
    _SYSROOT_CF_ENUM(__attribute__((__flag_enum__, __enum_extensibility__(open))), integer, name)
#endif

/* A typedef, usually of a string, whose constants Swift gathers in a type
 * of its own. "Extensible" lets others make values. */
#define CF_TYPED_ENUM __attribute__((__swift_newtype__(enum)))
#define CF_TYPED_EXTENSIBLE_ENUM __attribute__((__swift_newtype__(struct)))
#define CF_STRING_ENUM CF_TYPED_ENUM
#define CF_EXTENSIBLE_STRING_ENUM CF_TYPED_EXTENSIBLE_ENUM

/* The macOS and the iOS that a declaration is since, and until which it was
 * the one to use, with why not any more. Versions are written 10_2. */
#define CF_AVAILABLE(mac, phone) \
    __attribute__((__availability__(macos, introduced = mac), __availability__(ios, introduced = phone)))
#define CF_DEPRECATED(mac, macEnd, phone, phoneEnd, ...) \
    __attribute__((__availability__(macos, introduced = mac, deprecated = macEnd, message = "" __VA_ARGS__), \
                   __availability__(ios, introduced = phone, deprecated = phoneEnd, message = "" __VA_ARGS__)))

/* The same of macOS alone, for what iOS has never had. */
#define CF_AVAILABLE_MAC(mac) \
    __attribute__((__availability__(macos, introduced = mac), __availability__(ios, unavailable)))
#define CF_DEPRECATED_MAC(mac, macEnd, ...) \
    __attribute__((__availability__(macos, introduced = mac, deprecated = macEnd, message = "" __VA_ARGS__), \
                   __availability__(ios, unavailable)))
/* What the extension of an app may not use, with why. */
#define CF_EXTENSION_UNAVAILABLE(why) \
    __attribute__((__availability__(macosx_app_extension, unavailable, message = why), \
                   __availability__(ios_app_extension, unavailable, message = why)))

/* Names in Swift: another one, one hidden behind two underscores, or none. */
#define CF_SWIFT_NAME(name) __attribute__((__swift_name__(#name)))
#define CF_REFINED_FOR_SWIFT __attribute__((__swift_private__))
#define CF_SWIFT_UNAVAILABLE(why) __attribute__((__availability__(swift, unavailable, message = why)))

#endif
