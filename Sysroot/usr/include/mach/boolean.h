/* Mach's truth value: an int, unsigned on x86_64. */
#ifndef _SYSROOT_MACH_BOOLEAN_H
#define _SYSROOT_MACH_BOOLEAN_H

#ifdef __x86_64__
typedef unsigned int boolean_t;
#else
typedef int boolean_t;
#endif

#ifndef FALSE
#define FALSE 0
#endif
#ifndef TRUE
#define TRUE 1
#endif

#endif
