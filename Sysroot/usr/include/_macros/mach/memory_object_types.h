/* Function-like macros of <mach/memory_object_types.h>. */
#ifndef _SYSROOT_MACROS_MACH_MEMORY_OBJECT_TYPES_H_
#define _SYSROOT_MACROS_MACH_MEMORY_OBJECT_TYPES_H_

/* Whether a memory object has no information of this flavor. */
#define invalid_memory_object_flavor(f) \
    ((f) != MEMORY_OBJECT_PERFORMANCE_INFO && \
     (f) != MEMORY_OBJECT_ATTRIBUTE_INFO && \
     (f) != MEMORY_OBJECT_BEHAVIOR_INFO)

/* The caching mode (MAP_MEM_IO and so on) in the top byte of the flags:
 * read it, or assign it, leaving the other flags. */
#define GET_MAP_MEM(flags) (((unsigned int)(flags) >> 24) & 0xff)
#define SET_MAP_MEM(caching, flags) \
    ((flags) = (((unsigned int)(flags) & 0x00ffffff) | (((unsigned int)(caching) & 0xff) << 24)))

#endif
