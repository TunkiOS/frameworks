/* Function-like macros of <objc/objc-api.h>: the Objective-C runtime's
   availability annotations and its enumeration macros. */
#ifndef _SYSROOT_MACROS_OBJC_OBJC_API_H_
#define _SYSROOT_MACROS_OBJC_OBJC_API_H_

/* Available from version x of macOS, i of iOS, t of tvOS and w of watchOS on.
   The version b, for bridgeOS, goes unstated: no program is built for it
   with this sysroot, and a compiler sees none in the SDK's declarations. */
#define OBJC_AVAILABLE(x, i, t, w, b) \
    __OS_AVAILABILITY(macos, introduced=x) __OS_AVAILABILITY(ios, introduced=i) \
    __OS_AVAILABILITY(tvos, introduced=t) __OS_AVAILABILITY(watchos, introduced=w)

/* For macOS alone: the other platforms never had it. */
#define __sysroot_objc_macos_only \
    __OS_AVAILABILITY(ios, unavailable) __OS_AVAILABILITY(tvos, unavailable) \
    __OS_AVAILABILITY(watchos, unavailable)
#define OBJC_OSX_AVAILABLE_OTHERS_UNAVAILABLE(vers) \
    __OSX_AVAILABLE(vers) __sysroot_objc_macos_only
#define OBJC_OSX_DEPRECATED_OTHERS_UNAVAILABLE(_start, _dep, _msg) \
    __OSX_DEPRECATED(_start, _dep, _msg) __sysroot_objc_macos_only

/* Not for use, or use discouraged, everywhere; the message says why. */
#define OBJC_UNAVAILABLE(_msg) __attribute__((unavailable(_msg)))
#define OBJC_DEPRECATED(_msg) __attribute__((deprecated(_msg)))

/* Hidden from Swift only. */
#define OBJC_SWIFT_UNAVAILABLE(_msg) __OS_AVAILABILITY_MSG(swift, unavailable, _msg)

/* typedef OBJC_ENUM(type, name) { ... }; names an enumeration stored in
   the given integer type; OBJC_OPTIONS is the same for a set of flags. C has
   no enumerations of a chosen size to rely on, so there the name stands for
   the integer type and the enumerators are plain constants. So it is for
   flags in C++, which would not convert a combination of them back. */
#if defined(__OBJC__) || defined(__cplusplus)
#define OBJC_ENUM(_type, _name) enum _name : _type _name; enum _name : _type
#else
#define OBJC_ENUM(_type, _name) _type _name; enum
#endif
#if defined(__cplusplus)
#define OBJC_OPTIONS(_type, _name) _type _name; enum : _type
#else
#define OBJC_OPTIONS(_type, _name) OBJC_ENUM(_type, _name)
#endif

#endif
