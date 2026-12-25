/* Function-like macros of <mach/machine.h>: the parts of a processor subtype. */
#ifndef _SYSROOT_MACROS_MACH_MACHINE_H_
#define _SYSROOT_MACROS_MACH_MACHINE_H_

/* Intel subtypes hold a family in the low four bits and a model above it. */
#define CPU_SUBTYPE_INTEL(f, m) ((cpu_subtype_t)(f) + ((m) << 4))
#define CPU_SUBTYPE_INTEL_FAMILY(x) ((x) & CPU_SUBTYPE_INTEL_FAMILY_MAX)
#define CPU_SUBTYPE_INTEL_MODEL(x) ((x) >> 4)

/* Whether an arm64 subtype, its feature bits aside, has pointer
 * authentication, or is one of the X1 kinds. */
#define __sysroot_subtype_is(subtype, kind) \
    (((subtype) & ~CPU_SUBTYPE_MASK) == (unsigned int)(kind))
#define CPU_SUBTYPE_HAS_ARM64E(subtype) \
    (__sysroot_subtype_is(subtype, CPU_SUBTYPE_ARM64E) || __sysroot_subtype_is(subtype, CPU_SUBTYPE_ARM64E_X1))
#define CPU_SUBTYPE_HAS_ARM64X1(subtype) \
    (__sysroot_subtype_is(subtype, CPU_SUBTYPE_ARM64_X1) || __sysroot_subtype_is(subtype, CPU_SUBTYPE_ARM64E_X1))

/* The pointer-authentication ABI version among an arm64e subtype's feature bits. */
#define CPU_SUBTYPE_ARM64_PTR_AUTH_VERSION(x) (((x) & CPU_SUBTYPE_ARM64_PTR_AUTH_MASK) >> 24)

#endif
