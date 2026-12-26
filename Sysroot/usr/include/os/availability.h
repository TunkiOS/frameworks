/* Availability.h's macros under the names that programs use. See "Marking API
 * Availability in Objective-C" in Apple's documentation. */
#ifndef _SYSROOT_OS_AVAILABILITY_H
#define _SYSROOT_OS_AVAILABILITY_H

#include <Availability.h>

#define API_TO_BE_DEPRECATED __API_TO_BE_DEPRECATED
#define API_AVAILABLE(...) __API_AVAILABLE(__VA_ARGS__)
#define API_UNAVAILABLE(...) __API_UNAVAILABLE(__VA_ARGS__)
#define API_DEPRECATED(why, ...) __API_DEPRECATED(why, __VA_ARGS__)
#define API_DEPRECATED_WITH_REPLACEMENT(other, ...) __API_DEPRECATED_WITH_REPLACEMENT(other, __VA_ARGS__)
#define API_OBSOLETED(why, ...) __API_OBSOLETED(why, __VA_ARGS__)
#define API_OBSOLETED_WITH_REPLACEMENT(other, ...) __API_OBSOLETED_WITH_REPLACEMENT(other, __VA_ARGS__)

/* The same for every declaration between a beginning and an end, which nest:
 * API_AVAILABLE_BEGIN(macos(10.15)) ... API_AVAILABLE_END. They are clang's
 * "#pragma clang attribute"; a list of systems is one push, so that an end
 * need not know how many there were. */
#define _SYSROOT_PRAGMA(...) _SYSROOT_PRAGMA_TEXT(__VA_ARGS__)
#define _SYSROOT_PRAGMA_TEXT(...) _Pragma(#__VA_ARGS__)
#define _SYSROOT_BEGIN(attributes) \
    _SYSROOT_PRAGMA(clang attribute _sysroot_availability.push(attributes, apply_to = any( \
        function, variable(is_global), record, field, enum, enum_constant, type_alias, \
        objc_interface, objc_category, objc_protocol, objc_method, objc_property)))
#define _SYSROOT_END _Pragma("clang attribute _sysroot_availability.pop")

#define API_AVAILABLE_BEGIN(...) _SYSROOT_BEGIN(API_AVAILABLE(__VA_ARGS__))
#define API_AVAILABLE_END _SYSROOT_END
#define API_UNAVAILABLE_BEGIN(...) _SYSROOT_BEGIN(API_UNAVAILABLE(__VA_ARGS__))
#define API_UNAVAILABLE_END _SYSROOT_END
#define API_DEPRECATED_BEGIN(why, ...) _SYSROOT_BEGIN(API_DEPRECATED(why, __VA_ARGS__))
#define API_DEPRECATED_END _SYSROOT_END
#define API_DEPRECATED_WITH_REPLACEMENT_BEGIN(other, ...) \
    _SYSROOT_BEGIN(API_DEPRECATED_WITH_REPLACEMENT(other, __VA_ARGS__))
#define API_DEPRECATED_WITH_REPLACEMENT_END _SYSROOT_END

#endif
