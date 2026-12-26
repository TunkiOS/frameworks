/* What thread_info() tells of a thread. */
#ifndef _SYSROOT_MACH_THREAD_INFO_H
#define _SYSROOT_MACH_THREAD_INFO_H

#include <mach/message.h>

/* A flavor chooses the structure; the result is passed as its words. */
typedef natural_t thread_flavor_t;
typedef integer_t *thread_info_t;

/* The number pthread_threadid_np(3) gives, and where the thread's own data
 * and its dispatch queue are. */
struct thread_identifier_info {
    uint64_t thread_id;
    uint64_t thread_handle;
    uint64_t dispatch_qaddr;
};
typedef struct thread_identifier_info thread_identifier_info_data_t;
typedef struct thread_identifier_info *thread_identifier_info_t;

#define THREAD_IDENTIFIER_INFO 4
#define THREAD_IDENTIFIER_INFO_COUNT \
    ((mach_msg_type_number_t)(sizeof(thread_identifier_info_data_t) / sizeof(natural_t)))

#endif
