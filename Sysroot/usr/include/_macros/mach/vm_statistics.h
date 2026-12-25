/* Function-like macros of <mach/vm_statistics.h>: memory tags in allocation
 * flags, and a clamp for counters. */
#ifndef _SYSROOT_MACROS_MACH_VM_STATISTICS_H_
#define _SYSROOT_MACROS_MACH_VM_STATISTICS_H_

/* A counter clamped to what 32 bits hold. */
#define VM_STATISTICS_TRUNCATE_TO_32_BIT(value) \
    ((uint32_t)((value) > UINT32_MAX ? UINT32_MAX : (value)))

/* A memory tag travels in the top byte of the allocation flags. The first
 * two assign: one stores the flags' tag in `alias`, the other replaces the
 * tag in `flags`. */
#define VM_GET_FLAGS_ALIAS(flags, alias) \
    ((alias) = ((flags) & VM_FLAGS_ALIAS_MASK) >> 24)
#define VM_SET_FLAGS_ALIAS(flags, alias) \
    ((flags) = (((flags) & ~VM_FLAGS_ALIAS_MASK) | (((alias) & 0xff) << 24)))
#define VM_MAKE_TAG(tag) ((tag) << 24)

#endif
