/* The quality of service of a thread. See
 * pthread_set_qos_class_self_np(3). */
#ifndef _SYSROOT_PTHREAD_QOS_H
#define _SYSROOT_PTHREAD_QOS_H

#include <_darwin/pthread.h>
#include <sys/qos.h>

#pragma clang assume_nonnull begin

/* A class given to a thread for a while, over its own. */
typedef struct pthread_override_s *pthread_override_t;

__BEGIN_DECLS

int pthread_set_qos_class_self_np(qos_class_t, int);
int pthread_get_qos_class_np(pthread_t, qos_class_t *_Nullable _SYSROOT_RESTRICT, int *_Nullable _SYSROOT_RESTRICT);
int pthread_attr_set_qos_class_np(pthread_attr_t *, qos_class_t, int);
int pthread_attr_get_qos_class_np(pthread_attr_t *_SYSROOT_RESTRICT, qos_class_t *_Nullable _SYSROOT_RESTRICT,
                                  int *_Nullable _SYSROOT_RESTRICT);
pthread_override_t pthread_override_qos_class_start_np(pthread_t, qos_class_t, int);
int pthread_override_qos_class_end_np(pthread_override_t);

__END_DECLS

#pragma clang assume_nonnull end

#endif
