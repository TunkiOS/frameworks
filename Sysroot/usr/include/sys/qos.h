/* Quality of service classes: how a thread's work matters to the person at
 * the computer. See pthread_set_qos_class_self_np(3). */
#ifndef _SYSROOT_SYS_QOS_H
#define _SYSROOT_SYS_QOS_H

#include <sys/cdefs.h>

/* From the most urgent to the least. The type is an enumeration where the
 * language has ones of a given width, and a plain integer in C. */
#if defined(__cplusplus) || defined(__OBJC__)
typedef enum : unsigned int {
#else
typedef unsigned int qos_class_t;
enum {
#endif
    QOS_CLASS_USER_INTERACTIVE = 0x21,
    QOS_CLASS_USER_INITIATED = 0x19,
    QOS_CLASS_DEFAULT = 0x15,
    QOS_CLASS_UTILITY = 0x11,
    QOS_CLASS_BACKGROUND = 0x09,
    QOS_CLASS_UNSPECIFIED = 0x00
#if defined(__cplusplus) || defined(__OBJC__)
} qos_class_t;
#else
};
#endif
#define QOS_MIN_RELATIVE_PRIORITY (-15)

__BEGIN_DECLS

qos_class_t qos_class_self(void);
qos_class_t qos_class_main(void);

__END_DECLS

#endif
