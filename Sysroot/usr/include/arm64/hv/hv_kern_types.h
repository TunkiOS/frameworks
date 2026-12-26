/*
 * What the hypervisor in the kernel and the Hypervisor framework share on
 * arm64: results, what a guest may do with memory, and the message about an
 * access to memory that a program asked to hear of.
 */
#ifndef _SYSROOT_ARM64_HV_KERN_TYPES_H
#define _SYSROOT_ARM64_HV_KERN_TYPES_H

#include <mach/error.h>
#include <mach/message.h>
#include <stdint.h>

#ifdef __arm64__

/* Results: 0, or one of the hypervisor's own errors. */
typedef mach_error_t hv_return_t;
enum {
    HV_SUCCESS = 0,
    HV_ERROR = (int)0xfae94001,
    HV_BUSY = (int)0xfae94002,
    HV_BAD_ARGUMENT = (int)0xfae94003,
    HV_ILLEGAL_GUEST_STATE = (int)0xfae94004,
    HV_NO_RESOURCES = (int)0xfae94005,
    HV_NO_DEVICE = (int)0xfae94006,
    HV_DENIED = (int)0xfae94007,
    HV_EXISTS = (int)0xfae94008,
    HV_UNSUPPORTED = (int)0xfae9400f,
};

/* What the guest may do with memory, joined with |. */
typedef uint64_t hv_memory_flags_t;
enum {
    HV_MEMORY_READ = 1 << 0,
    HV_MEMORY_WRITE = 1 << 1,
    HV_MEMORY_EXEC = 1 << 2,
};

/* An access to memory, and the Mach message that tells of it. */
typedef struct {
    uint64_t context;
    uint64_t ipa;
    uint64_t value;
    uint32_t access_size;
    uint32_t access_type;
} hv_data_abort_notification_t;
typedef struct {
    mach_msg_header_t header;
    hv_data_abort_notification_t body;
} hv_vm_mem_access_msg_t;

#endif

#endif
