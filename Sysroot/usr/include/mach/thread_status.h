/* A thread's registers, as thread_get_state() gives them. A flavor chooses
 * the set; the structures are the ones a signal handler is given. */
#ifndef _SYSROOT_MACH_THREAD_STATUS_H
#define _SYSROOT_MACH_THREAD_STATUS_H

#include <_darwin/mcontext.h>
#include <mach/message.h>

typedef int thread_state_flavor_t;
typedef natural_t *thread_state_t;

#if defined(__arm64__)
typedef struct __darwin_arm_thread_state64 arm_thread_state64_t;
#define ARM_THREAD_STATE64 6
#define ARM_THREAD_STATE64_COUNT ((mach_msg_type_number_t)(sizeof(arm_thread_state64_t) / sizeof(natural_t)))
#define THREAD_STATE_NONE 5
#elif defined(__x86_64__)
typedef struct __darwin_x86_thread_state64 x86_thread_state64_t;
#define x86_THREAD_STATE64 4
#define x86_THREAD_STATE64_COUNT ((mach_msg_type_number_t)(sizeof(x86_thread_state64_t) / sizeof(natural_t)))
#define THREAD_STATE_NONE 13
#endif

#endif
