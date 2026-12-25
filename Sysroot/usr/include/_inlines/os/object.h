/* The macros that take the place of os_retain and os_release in Objective-C.
   They are here rather than ahead of the declarations because the header
   declares the functions of those names first. */
#ifndef _SYSROOT_INLINES_OS_OBJECT_H_
#define _SYSROOT_INLINES_OS_OBJECT_H_

#if defined(__OBJC__)
/* An os object is an Objective-C object there: add or give up a reference. */
#define os_retain(object) [(object) retain]
#define os_release(object) [(object) release]
#endif

#endif
