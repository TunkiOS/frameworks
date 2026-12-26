/*
 * Saying which versions of which systems have a declaration, and asking which
 * versions a program is built for.
 *
 *   __API_AVAILABLE(macos(10.15), ios(13.0))
 *   __API_UNAVAILABLE(tvos, watchos)
 *   __API_DEPRECATED("why", macos(10.4, 12.0))
 *   __API_DEPRECATED_WITH_REPLACEMENT("other", macos(10.4, 12.0))
 *   __API_OBSOLETED("why", macos(10.4, 12.0, 26.0))
 *
 * Each takes any number of systems, and becomes an attribute with clang's
 * "availability" for each of them (see "Attributes in Clang"). os/availability.h
 * gives the same macros without the underscores.
 */
#ifndef _SYSROOT_AVAILABILITY_H
#define _SYSROOT_AVAILABILITY_H

#include <AvailabilityVersions.h>

/* What the program is built for: the oldest version it runs on, which the
 * compiler takes from its target, and the newest that this sysroot knows. */
#if __is_target_os(macos) && !defined(__MAC_OS_X_VERSION_MIN_REQUIRED)
#define __MAC_OS_X_VERSION_MIN_REQUIRED __ENVIRONMENT_OS_VERSION_MIN_REQUIRED__
#elif __is_target_os(ios) && !defined(__IPHONE_OS_VERSION_MIN_REQUIRED)
#define __IPHONE_OS_VERSION_MIN_REQUIRED __ENVIRONMENT_OS_VERSION_MIN_REQUIRED__
#elif __is_target_os(tvos) && !defined(__TV_OS_VERSION_MIN_REQUIRED)
#define __TV_OS_VERSION_MIN_REQUIRED __ENVIRONMENT_OS_VERSION_MIN_REQUIRED__
#elif __is_target_os(watchos) && !defined(__WATCH_OS_VERSION_MIN_REQUIRED)
#define __WATCH_OS_VERSION_MIN_REQUIRED __ENVIRONMENT_OS_VERSION_MIN_REQUIRED__
#endif
#if __is_target_os(macos) && !defined(__MAC_OS_X_VERSION_MAX_ALLOWED)
#define __MAC_OS_X_VERSION_MAX_ALLOWED 260500
#elif __is_target_os(ios) && !defined(__IPHONE_OS_VERSION_MAX_ALLOWED)
#define __IPHONE_OS_VERSION_MAX_ALLOWED 260500
#elif __is_target_os(tvos) && !defined(__TV_OS_VERSION_MAX_ALLOWED)
#define __TV_OS_VERSION_MAX_ALLOWED 260500
#elif __is_target_os(watchos) && !defined(__WATCH_OS_VERSION_MAX_ALLOWED)
#define __WATCH_OS_VERSION_MAX_ALLOWED 260500
#endif

/* The version of a deprecation that is announced and not yet dated. */
#define __API_TO_BE_DEPRECATED 100000

/*
 * Doing something for each item of a list. _SYSROOT_EACH(f, x, a, b, c) is
 * f(x, a), f(x, b), f(x, c). A macro is not expanded inside its own expansion,
 * so a step leaves the next one's name and its arguments apart, and
 * _SYSROOT_REPEAT reads the text again, 256 times, joining them each time.
 * The list ends in an empty item, so that no step is without a rest.
 */
#define _SYSROOT_REPEAT(...) _SYSROOT_REPEAT_16(_SYSROOT_REPEAT_16(_SYSROOT_REPEAT_16(_SYSROOT_REPEAT_16(__VA_ARGS__))))
#define _SYSROOT_REPEAT_16(...) _SYSROOT_REPEAT_4(_SYSROOT_REPEAT_4(_SYSROOT_REPEAT_4(_SYSROOT_REPEAT_4(__VA_ARGS__))))
#define _SYSROOT_REPEAT_4(...) _SYSROOT_READ(_SYSROOT_READ(_SYSROOT_READ(_SYSROOT_READ(__VA_ARGS__))))
#define _SYSROOT_READ(...) __VA_ARGS__
#define _SYSROOT_LATER
#define _SYSROOT_EACH_NAME() _SYSROOT_EACH_STEP
#define _SYSROOT_EACH_STEP(f, x, item, ...) \
    f(x, item) __VA_OPT__(, _SYSROOT_EACH_NAME _SYSROOT_LATER ()(f, x, __VA_ARGS__))
#define _SYSROOT_EACH(f, x, ...) __VA_OPT__(_SYSROOT_REPEAT(_SYSROOT_EACH_STEP(f, x, __VA_ARGS__, )))

/* A system with its versions, "ios(13.0)", as the start of the attribute's
 * arguments, "ios, 13.0": the prefix makes the system's name a macro's. */
#define _SYSROOT_ON_macos(...) macos, __VA_ARGS__
#define _SYSROOT_ON_macosx(...) macos, __VA_ARGS__
#define _SYSROOT_ON_ios(...) ios, __VA_ARGS__
#define _SYSROOT_ON_tvos(...) tvos, __VA_ARGS__
#define _SYSROOT_ON_watchos(...) watchos, __VA_ARGS__
#define _SYSROOT_ON_visionos(...) visionos, __VA_ARGS__
#define _SYSROOT_ON_macCatalyst(...) macCatalyst, __VA_ARGS__
#define _SYSROOT_ON_macosApplicationExtension(...) macOSApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_iosApplicationExtension(...) iOSApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_tvosApplicationExtension(...) tvOSApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_watchosApplicationExtension(...) watchOSApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_visionosApplicationExtension(...) visionOSApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_macCatalystApplicationExtension(...) macCatalystApplicationExtension, __VA_ARGS__
#define _SYSROOT_ON_driverkit(...) driverkit, __VA_ARGS__

/* All of them, whose versions have been the same since 26. A compiler that
 * does not know the name leaves it out. */
#define _SYSROOT_ON_anyappleos(...) anyappleos, __VA_ARGS__

/* One item of the attribute's list. The extra step expands it before it is
 * taken apart. */
#define _SYSROOT_SINCE(x, item) _SYSROOT_SINCE_ATTRIBUTE(_SYSROOT_ON_##item)
#define _SYSROOT_SINCE_ATTRIBUTE(...) _SYSROOT_SINCE_PARTS(__VA_ARGS__)
#define _SYSROOT_SINCE_PARTS(system, first) \
    __availability__(system, introduced = first)

#define _SYSROOT_UNTIL(why, item) _SYSROOT_UNTIL_ATTRIBUTE(why, _SYSROOT_ON_##item)
#define _SYSROOT_UNTIL_ATTRIBUTE(...) _SYSROOT_UNTIL_PARTS(__VA_ARGS__)
#define _SYSROOT_UNTIL_PARTS(why, system, first, last) \
    __availability__(system, introduced = first, deprecated = last, message = why)

#define _SYSROOT_INSTEAD(other, item) _SYSROOT_INSTEAD_ATTRIBUTE(other, _SYSROOT_ON_##item)
#define _SYSROOT_INSTEAD_ATTRIBUTE(...) _SYSROOT_INSTEAD_PARTS(__VA_ARGS__)
#define _SYSROOT_INSTEAD_PARTS(other, system, first, last) \
    __availability__(system, introduced = first, deprecated = last, replacement = other)

/* The third version is the first that no longer has it. */
#define _SYSROOT_ENDED(why, item) _SYSROOT_ENDED_ATTRIBUTE(why, _SYSROOT_ON_##item)
#define _SYSROOT_ENDED_ATTRIBUTE(...) _SYSROOT_ENDED_PARTS(__VA_ARGS__)
#define _SYSROOT_ENDED_PARTS(why, system, first, last, end) \
    __availability__(system, introduced = first, deprecated = last, obsoleted = end, message = why)

#define _SYSROOT_ENDED_INSTEAD(other, item) _SYSROOT_ENDED_INSTEAD_ATTRIBUTE(other, _SYSROOT_ON_##item)
#define _SYSROOT_ENDED_INSTEAD_ATTRIBUTE(...) _SYSROOT_ENDED_INSTEAD_PARTS(__VA_ARGS__)
#define _SYSROOT_ENDED_INSTEAD_PARTS(other, system, first, last, end) \
    __availability__(system, introduced = first, deprecated = last, obsoleted = end, replacement = other)

#define _SYSROOT_NEVER(x, name) _SYSROOT_NEVER_ATTRIBUTE(_SYSROOT_ON_##name())
#define _SYSROOT_NEVER_ATTRIBUTE(...) _SYSROOT_NEVER_PARTS(__VA_ARGS__)
#define _SYSROOT_NEVER_PARTS(system, ...) __availability__(system, unavailable)

#define __API_AVAILABLE(...) __attribute__((_SYSROOT_EACH(_SYSROOT_SINCE, 0, __VA_ARGS__)))
#define __API_UNAVAILABLE(...) __attribute__((_SYSROOT_EACH(_SYSROOT_NEVER, 0, __VA_ARGS__)))
#define __API_DEPRECATED(why, ...) __attribute__((_SYSROOT_EACH(_SYSROOT_UNTIL, why, __VA_ARGS__)))
#define __API_DEPRECATED_WITH_REPLACEMENT(other, ...) __attribute__((_SYSROOT_EACH(_SYSROOT_INSTEAD, other, __VA_ARGS__)))
#define __API_OBSOLETED(why, ...) __attribute__((_SYSROOT_EACH(_SYSROOT_ENDED, why, __VA_ARGS__)))
#define __API_OBSOLETED_WITH_REPLACEMENT(other, ...) __attribute__((_SYSROOT_EACH(_SYSROOT_ENDED_INSTEAD, other, __VA_ARGS__)))

/* The forms for one system: any system with any of the attribute's arguments,
 * and then each system by itself. */
#define _SYSROOT_AVAILABILITY(system, ...) __attribute__((__availability__(system, __VA_ARGS__)))
#define __OS_AVAILABILITY(system, availability) _SYSROOT_AVAILABILITY(system, availability)
#define __OS_AVAILABILITY_MSG(system, availability, why) _SYSROOT_AVAILABILITY(system, availability, message = why)
#define __OSX_DEPRECATED(first, last, why) _SYSROOT_AVAILABILITY(macos, introduced = first, deprecated = last, message = why)
#define __IOS_DEPRECATED(first, last, why) _SYSROOT_AVAILABILITY(ios, introduced = first, deprecated = last, message = why)
#define __TVOS_DEPRECATED(first, last, why) _SYSROOT_AVAILABILITY(tvos, introduced = first, deprecated = last, message = why)
#define __WATCHOS_DEPRECATED(first, last, why) _SYSROOT_AVAILABILITY(watchos, introduced = first, deprecated = last, message = why)
#define __OSX_AVAILABLE(first) _SYSROOT_AVAILABILITY(macos, introduced = first)
#define __IOS_AVAILABLE(first) _SYSROOT_AVAILABILITY(ios, introduced = first)
#define __TVOS_AVAILABLE(first) _SYSROOT_AVAILABILITY(tvos, introduced = first)
#define __WATCHOS_AVAILABLE(first) _SYSROOT_AVAILABILITY(watchos, introduced = first)
#define __OSX_UNAVAILABLE _SYSROOT_AVAILABILITY(macos, unavailable)
#define __IOS_UNAVAILABLE _SYSROOT_AVAILABILITY(ios, unavailable)
#define __TVOS_UNAVAILABLE _SYSROOT_AVAILABILITY(tvos, unavailable)
#define __WATCHOS_UNAVAILABLE _SYSROOT_AVAILABILITY(watchos, unavailable)
#define __IOS_PROHIBITED _SYSROOT_AVAILABILITY(ios, unavailable)
#define __TVOS_PROHIBITED _SYSROOT_AVAILABILITY(tvos, unavailable)
#define __WATCHOS_PROHIBITED _SYSROOT_AVAILABILITY(watchos, unavailable)

/* The oldest forms, which take the numbers above and not versions. They say
 * nothing to the compiler here: they mark what every supported version has. */
#define __OSX_AVAILABLE_STARTING(mac, iphone)
#define __OSX_AVAILABLE_BUT_DEPRECATED(mac, mac_last, iphone, iphone_last)
#define __OSX_AVAILABLE_BUT_DEPRECATED_MSG(mac, mac_last, iphone, iphone_last, why)

#endif
