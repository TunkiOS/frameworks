#pragma once
#include <os/availability.h>
#ifdef __x86_64__
#include <Hypervisor/hv_base.h>
#include <Kernel/kern/hv_io_notifier.h>
#include <mach/message.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __x86_64__

enum {
    HV_CAP_VCPUMAX,
    HV_CAP_ADDRSPACEMAX
};
typedef uint64_t hv_capability_t;

enum {
    HV_VM_SPACE_DEFAULT = (0ULL)
};
typedef unsigned int hv_vm_space_t;

enum {
    HV_VM_DEFAULT = (0ULL << 0),
    HV_VM_SPECIFY_MITIGATIONS = (1ULL << 0),
    HV_VM_MITIGATION_A_ENABLE = (1ULL << 1),
    HV_VM_MITIGATION_B_ENABLE = (1ULL << 2),
    HV_VM_MITIGATION_C_ENABLE = (1ULL << 3),
    HV_VM_MITIGATION_D_ENABLE = (1ULL << 4),
    HV_VM_MITIGATION_E_ENABLE = (1ULL << 6),
    HV_VM_ACCEL_APIC = (1ULL) << 10
};
typedef uint64_t hv_vm_options_t;

enum {
    HV_VCPU_DEFAULT = (0ULL),
    HV_VCPU_ACCEL_RDPMC = (1ULL << 0),
    HV_VCPU_TSC_RELATIVE = (1ULL << 1)
};
typedef uint64_t hv_vcpu_options_t;

enum {
    HV_MEMORY_READ = (1ULL << 0),
    HV_MEMORY_WRITE = (1ULL << 1),
    HV_MEMORY_EXEC = (1ULL << 2),
    HV_MEMORY_UEXEC = (1ULL << 3),
    HV_MEMORY_MAXPROT = (1ULL << 4),
    HV_MEMORY_MAXPROT_READ = (1ULL << 5),
    HV_MEMORY_MAXPROT_WRITE = (1ULL << 6),
    HV_MEMORY_MAXPROT_EXEC = (1ULL << 7),
    HV_MEMORY_MAXPROT_UEXEC = (1ULL << 8)
};
typedef uint64_t hv_memory_flags_t;

enum {
    HV_MSR_NONE = 0,
    HV_MSR_READ = (1U << 0),
    HV_MSR_WRITE = (1U << 1)
};
typedef uint32_t hv_msr_flags_t;

enum {
    HV_ION_NONE = kHV_ION_NONE,
    HV_ION_ANY_VALUE = kHV_ION_ANY_VALUE,
    HV_ION_ANY_SIZE = kHV_ION_ANY_SIZE,
    HV_ION_EXIT_FULL = kHV_ION_EXIT_FULL
};
typedef uint32_t hv_ion_flags_t;

typedef struct {
    mach_msg_header_t header;
    uint64_t addr;
    uint64_t size;
    uint64_t value;
    mach_msg_trailer_t trailer;
} hv_ion_message_t;
typedef unsigned int hv_vcpuid_t;
typedef const void *hv_uvaddr_t;
typedef uint64_t hv_gpaddr_t;

typedef enum : uint32_t {
    HV_VM_EXITINFO_VMX = 1,
    HV_VM_EXITINFO_INIT_AP = 2,
    HV_VM_EXITINFO_STARTUP_AP = 3,
    HV_VM_EXITINFO_IOAPIC_EOI = 4,
    HV_VM_EXITINFO_INJECT_EXCP = 5,
    HV_VM_EXITINFO_SMI = 6,
    HV_VM_EXITINFO_APIC_ACCESS_READ = 7
} hv_vm_exitinfo_t;

typedef enum : uint64_t {
    HV_APIC_CTRL_DEFAULT = 0,
    HV_APIC_CTRL_EOI_ICR_TPR = (1ULL) << 0,
    HV_APIC_CTRL_GUEST_IDLE = (1ULL) << 1,
    HV_APIC_CTRL_NO_TIMER = (1ULL) << 2,
    HV_APIC_CTRL_IOAPIC_EOI = (1ULL) << 3
} hv_apic_ctrl_t;

typedef enum : uint32_t {
    HV_APIC_LVT_FLAVOR_TIMER = 1
} hv_apic_lvt_flavor_t;

typedef enum : uint32_t {
    HV_APIC_EDGE_TRIGGER = 0,
    HV_APIC_EDGE_TRIGGER_AEOI = 1,
    HV_APIC_LEVEL_TRIGGER = 2
} hv_apic_intr_trigger_t;
#endif

#ifdef __cplusplus
}
#endif
