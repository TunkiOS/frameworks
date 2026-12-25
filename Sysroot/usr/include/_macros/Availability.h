/* Function-like macros of <Availability.h>: availability annotations, each
   expanding to clang availability attributes. */
#ifndef _SYSROOT_MACROS_AVAILABILITY_H_
#define _SYSROOT_MACROS_AVAILABILITY_H_

/* The general form: one attribute for a platform, with or without a message. */
#define __OS_AVAILABILITY(_target,_availability) __attribute__((availability(_target,_availability)))
#define __OS_AVAILABILITY_MSG(_target,_availability,_msg) __attribute__((availability(_target,_availability,message=_msg)))

/* Older annotations that take version names (__MAC_10_5, __IPHONE_2_0).
   This sysroot serves macOS, so only the macOS names count: they select the
   attribute <AvailabilityInternalLegacy.h> keeps under that name. */
#define __OSX_AVAILABLE_STARTING(_osx,_ios) __AVAILABILITY_INTERNAL##_osx
#define __OSX_AVAILABLE_BUT_DEPRECATED(_osxIntro,_osxDep,_iosIntro,_iosDep) __AVAILABILITY_INTERNAL##_osxIntro##_DEP##_osxDep
#define __OSX_AVAILABLE_BUT_DEPRECATED_MSG(_osxIntro,_osxDep,_iosIntro,_iosDep,_msg) __AVAILABILITY_INTERNAL##_osxIntro##_DEP##_osxDep##_MSG(_msg)

/* Not for use in app extensions, on macOS, on iOS, or on both. */
#define __OSX_EXTENSION_UNAVAILABLE(_msg) __OS_AVAILABILITY_MSG(macOSApplicationExtension,unavailable,_msg)
#define __IOS_EXTENSION_UNAVAILABLE(_msg) __OS_AVAILABILITY_MSG(iOSApplicationExtension,unavailable,_msg)
#define __OS_EXTENSION_UNAVAILABLE(_msg) __OSX_EXTENSION_UNAVAILABLE(_msg) __IOS_EXTENSION_UNAVAILABLE(_msg)

/* Per-platform annotations that take dotted versions: introduced in _vers,
   or introduced in _start and deprecated in _dep with an explanation. */
#define __OSX_AVAILABLE(_vers) __OS_AVAILABILITY(macos,introduced=_vers)
#define __OSX_DEPRECATED(_start,_dep,_msg) \
    __attribute__((availability(macos,introduced=_start))) __attribute__((availability(macos,deprecated=_dep,message=_msg)))
#define __IOS_AVAILABLE(_vers) __OS_AVAILABILITY(ios,introduced=_vers)
#define __IOS_DEPRECATED(_start,_dep,_msg) \
    __attribute__((availability(ios,introduced=_start))) __attribute__((availability(ios,deprecated=_dep,message=_msg)))
#define __TVOS_AVAILABLE(_vers) __OS_AVAILABILITY(tvos,introduced=_vers)
#define __TVOS_DEPRECATED(_start,_dep,_msg) \
    __attribute__((availability(tvos,introduced=_start))) __attribute__((availability(tvos,deprecated=_dep,message=_msg)))
#define __WATCHOS_AVAILABLE(_vers) __OS_AVAILABILITY(watchos,introduced=_vers)
#define __WATCHOS_DEPRECATED(_start,_dep,_msg) \
    __attribute__((availability(watchos,introduced=_start))) __attribute__((availability(watchos,deprecated=_dep,message=_msg)))

/* Hidden from Swift, with an explanation. */
#define __SWIFT_UNAVAILABLE_MSG(_msg) __OS_AVAILABILITY_MSG(swift,unavailable,_msg)

/* One availability attribute for each platform argument, such as
   macos(10.12), ios(10.0): available from that version on. */
#define __API_AVAILABLE(...) __sysroot_av_each(__sysroot_av_a,~,__VA_ARGS__)

/* Deprecated: a message or the name of a replacement comes first, then
   platform(introduced, deprecated) arguments. */
#define __API_DEPRECATED(...) __sysroot_av_each(__API_D,__VA_ARGS__)
#define __API_DEPRECATED_WITH_REPLACEMENT(...) __sysroot_av_each(__API_DR,__VA_ARGS__)

/* Obsoleted: as deprecated, with platform(introduced, deprecated, obsoleted)
   arguments. */
#define __API_OBSOLETED(...) __sysroot_av_each(__API_O,__VA_ARGS__)
#define __API_OBSOLETED_WITH_REPLACEMENT(...) __sysroot_av_each(__API_OR,__VA_ARGS__)

/* Not available on each of the platforms named. */
#define __API_UNAVAILABLE(...) __sysroot_av_each(__sysroot_av_u,~,__VA_ARGS__)

/* Region forms: everything declared up to the matching _END gets the
   attributes. They open one attribute group and add an attribute to it for
   each platform argument; the _END macro closes the group. */
#define __API_AVAILABLE_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_a_begin,~,__VA_ARGS__)
#define __API_DEPRECATED_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_D_BEGIN,__VA_ARGS__)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_DR_BEGIN,__VA_ARGS__)
#define __API_OBSOLETED_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_o_begin,__VA_ARGS__)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_OR_BEGIN,__VA_ARGS__)
#define __API_UNAVAILABLE_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_u_begin,~,__VA_ARGS__)

/* The region form for system-only interfaces opens nothing, as its _END
   closes nothing. */
#define __SPI_AVAILABLE_BEGIN(...)

#endif
