/* Function-like macros of <sys/qos.h>: declaring the quality of service
 * classes. */
#ifndef _SYSROOT_MACROS_SYS_QOS_H_
#define _SYSROOT_MACROS_SYS_QOS_H_

/* Declare the enumerators given and the type name_t for their values. In C
 * that type is the integer type itself; in Objective-C and C++ it is an enumeration
 * stored in that type. */
#if defined(__OBJC__) || defined(__cplusplus)
#define __QOS_ENUM(name, type, ...) \
    typedef enum : type { __VA_ARGS__ } name##_t
#else
#define __QOS_ENUM(name, type, ...) \
    typedef type name##_t; \
    enum { __VA_ARGS__ }
#endif

/* The availability of an enumerator. */
#define __QOS_CLASS_AVAILABLE(...) __API_AVAILABLE(__VA_ARGS__)

#endif
