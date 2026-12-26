/* What mach_vm_region() tells of a region of memory. */
#ifndef _SYSROOT_MACH_VM_REGION_H
#define _SYSROOT_MACH_VM_REGION_H

#include <mach/mach_types.h>

/* A flavor chooses the structure; the result is passed as its words. */
typedef int vm_region_flavor_t;
typedef int *vm_region_info_t;
typedef int vm_behavior_t;

/* The structure is packed to four bytes: the offset is not aligned. */
#pragma pack(push, 4)
struct vm_region_basic_info_64 {
    vm_prot_t protection;
    vm_prot_t max_protection;
    vm_inherit_t inheritance;
    boolean_t shared;
    boolean_t reserved;
    memory_object_offset_t offset;
    vm_behavior_t behavior;
    unsigned short user_wired_count;
};
#pragma pack(pop)
typedef struct vm_region_basic_info_64 vm_region_basic_info_data_64_t;
typedef struct vm_region_basic_info_64 *vm_region_basic_info_64_t;

#define VM_REGION_BASIC_INFO_64 9
#define VM_REGION_BASIC_INFO_COUNT_64 \
    ((mach_msg_type_number_t)(sizeof(vm_region_basic_info_data_64_t) / sizeof(int)))

#endif
