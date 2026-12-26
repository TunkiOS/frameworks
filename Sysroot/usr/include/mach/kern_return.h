/* What a Mach call returns: KERN_SUCCESS, or why it failed.
 * mach_error_string() (<mach/mach_error.h>) puts a code into words. */
#ifndef _SYSROOT_MACH_KERN_RETURN_H
#define _SYSROOT_MACH_KERN_RETURN_H

typedef int kern_return_t;

#define KERN_SUCCESS 0

/* An argument is wrong, or names nothing. */
#define KERN_INVALID_ADDRESS 1
#define KERN_INVALID_ARGUMENT 4
#define KERN_INVALID_NAME 15
#define KERN_INVALID_TASK 16
#define KERN_INVALID_RIGHT 17
#define KERN_INVALID_VALUE 18
#define KERN_INVALID_CAPABILITY 20
#define KERN_INVALID_HOST 22

/* The caller may not do it. */
#define KERN_PROTECTION_FAILURE 2
#define KERN_NO_ACCESS 8
#define KERN_NOT_SUPPORTED 46
#define KERN_DENIED 53

/* It could not be done now, or at all. */
#define KERN_NO_SPACE 3
#define KERN_FAILURE 5
#define KERN_RESOURCE_SHORTAGE 6
#define KERN_MEMORY_FAILURE 9
#define KERN_MEMORY_ERROR 10
#define KERN_ABORTED 14
#define KERN_TERMINATED 37
#define KERN_OPERATION_TIMED_OUT 49

#endif
