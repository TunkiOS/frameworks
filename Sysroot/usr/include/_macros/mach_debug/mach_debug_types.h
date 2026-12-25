/* Function-like macro of <mach_debug/mach_debug_types.h>. */
#ifndef _SYSROOT_MACROS_MACH_DEBUG_MACH_DEBUG_TYPES_H_
#define _SYSROOT_MACROS_MACH_DEBUG_MACH_DEBUG_TYPES_H_

/* The format of a core file's next key, moved to the place of the existing
 * key's format. */
#define MACH_CORE_FILEHEADER_V2_FLAGS_NEXT_KEY_FORMAT_TO_KEY_FORMAT(x) \
    (((x) & MACH_CORE_FILEHEADER_V2_FLAGS_NEXT_COREFILE_KEY_FORMAT_MASK) >> 8)

#endif
