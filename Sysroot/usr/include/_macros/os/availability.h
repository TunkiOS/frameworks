/* Function-like macros of <os/availability.h>: the availability annotations
   without the leading underscores. */
#ifndef _SYSROOT_MACROS_OS_AVAILABILITY_H_
#define _SYSROOT_MACROS_OS_AVAILABILITY_H_

/* One availability attribute for each platform argument, such as
   macos(10.12), ios(10.0): available from that version on. */
#define API_AVAILABLE(...) __sysroot_av_each(__sysroot_av_a,~,__VA_ARGS__)

/* Deprecated: a message or the name of a replacement comes first, then
   platform(introduced, deprecated) arguments. */
#define API_DEPRECATED(...) __sysroot_av_each(__API_D,__VA_ARGS__)
#define API_DEPRECATED_WITH_REPLACEMENT(...) __sysroot_av_each(__API_DR,__VA_ARGS__)

/* Obsoleted: as deprecated, with platform(introduced, deprecated, obsoleted)
   arguments. */
#define API_OBSOLETED(...) __sysroot_av_each(__API_O,__VA_ARGS__)
#define API_OBSOLETED_WITH_REPLACEMENT(...) __sysroot_av_each(__API_OR,__VA_ARGS__)

/* Not available on each of the platforms named. */
#define API_UNAVAILABLE(...) __sysroot_av_each(__sysroot_av_u,~,__VA_ARGS__)

/* Region forms: everything declared up to the matching _END gets the
   attributes. They open one attribute group and add an attribute to it for
   each platform argument; the _END macro closes the group. */
#define API_AVAILABLE_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_a_begin,~,__VA_ARGS__)
#define API_DEPRECATED_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_D_BEGIN,__VA_ARGS__)
#define API_DEPRECATED_WITH_REPLACEMENT_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_DR_BEGIN,__VA_ARGS__)
#define API_OBSOLETED_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_o_begin,__VA_ARGS__)
#define API_OBSOLETED_WITH_REPLACEMENT_BEGIN(...) __sysroot_av_open __sysroot_av_each(__API_OR_BEGIN,__VA_ARGS__)
#define API_UNAVAILABLE_BEGIN(...) __sysroot_av_open __sysroot_av_each(__sysroot_av_u_begin,~,__VA_ARGS__)

/* The region form for system-only interfaces opens nothing, as its _END
   closes nothing. */
#define SPI_AVAILABLE_BEGIN(...)

#endif
