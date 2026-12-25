/* Function-like macros of <mach_debug/zone_info.h>: the two parts of
 * mzi_collectable. */
#ifndef _SYSROOT_MACROS_MACH_DEBUG_ZONE_INFO_H_
#define _SYSROOT_MACROS_MACH_DEBUG_ZONE_INFO_H_

/* A byte count sits above a flag in bit 0. The setters assign to `val`,
 * each leaving the other part. */
#define GET_MZI_COLLECTABLE_BYTES(val) ((val) >> 1)
#define GET_MZI_COLLECTABLE_FLAG(val) ((val) & 1)
#define SET_MZI_COLLECTABLE_BYTES(val, size) \
    ((val) = ((val) & 1) | ((uint64_t)(size) << 1))
#define SET_MZI_COLLECTABLE_FLAG(val, flag) \
    ((val) = ((val) & ~(uint64_t)1) | ((flag) ? 1 : 0))

#endif
