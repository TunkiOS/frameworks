/* What a memory entry is made of and how: bits beside the protection given to
 * mach_make_memory_entry_64. */
#ifndef _SYSROOT_MACH_MEMORY_OBJECT_TYPES_H
#define _SYSROOT_MACH_MEMORY_OBJECT_TYPES_H

#include <mach/mach_types.h>

/* How the memory is cached. */
#define MAP_MEM_NOOP 0
#define MAP_MEM_COPYBACK 1
#define MAP_MEM_IO 2
#define MAP_MEM_WTHRU 3
#define MAP_MEM_WCOMB 4
#define MAP_MEM_INNERWBACK 5
#define MAP_MEM_POSTED 6
#define MAP_MEM_RT 7

/* New memory, the memory itself, or a copy of it. */
#define MAP_MEM_ONLY 0x10000
#define MAP_MEM_NAMED_CREATE 0x20000
#define MAP_MEM_PURGABLE 0x40000
#define MAP_MEM_NAMED_REUSE 0x80000
#define MAP_MEM_USE_DATA_ADDR 0x100000
#define MAP_MEM_VM_COPY 0x200000
#define MAP_MEM_VM_SHARE 0x400000
#define MAP_MEM_4K_DATA_ADDR 0x800000

#endif
