/* The integers of Objective-C's interfaces: as wide as a pointer. */
#ifndef _SYSROOT_OBJC_NSOBJCRUNTIME_H
#define _SYSROOT_OBJC_NSOBJCRUNTIME_H

#include <objc/objc.h>

typedef long NSInteger;
typedef unsigned long NSUInteger;

#define NSIntegerMax __LONG_MAX__
#define NSIntegerMin (-NSIntegerMax - 1L)
#define NSUIntegerMax (NSIntegerMax * 2UL + 1UL)
#define NSINTEGER_DEFINED 1

#endif
