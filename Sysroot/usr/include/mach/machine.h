/* Processors: the family and the member of it that code is built for, as
 * Mach-O files record them. */
#ifndef _SYSROOT_MACH_MACHINE_H
#define _SYSROOT_MACH_MACHINE_H

#include <mach/vm_types.h>

typedef integer_t cpu_type_t;
typedef integer_t cpu_subtype_t;

/* Set in a type for a family's 64-bit form. */
#define CPU_ARCH_ABI64 0x01000000

#define CPU_TYPE_X86 ((cpu_type_t)7)
#define CPU_TYPE_X86_64 (CPU_TYPE_X86 | CPU_ARCH_ABI64)
#define CPU_TYPE_ARM ((cpu_type_t)12)
#define CPU_TYPE_ARM64 (CPU_TYPE_ARM | CPU_ARCH_ABI64)

#define CPU_SUBTYPE_X86_64_ALL ((cpu_subtype_t)3)
#define CPU_SUBTYPE_ARM64_ALL ((cpu_subtype_t)0)
#define CPU_SUBTYPE_ARM64E ((cpu_subtype_t)2)

#endif
