/* Mach's machine-dependent integers: addresses, sizes and the two word
 * types that the rest of the interface is made of. */
#ifndef _SYSROOT_MACH_VM_TYPES_H
#define _SYSROOT_MACH_VM_TYPES_H

#include <_darwin/types.h>
#include <stdint.h>

typedef __darwin_natural_t natural_t;
typedef int integer_t;

/* In the caller's own address space. */
typedef uintptr_t vm_offset_t;
typedef vm_offset_t vm_address_t;
typedef uintptr_t vm_size_t;

/* In any task's, whatever the caller's pointers are like. */
typedef uint64_t mach_vm_address_t;
typedef uint64_t mach_vm_offset_t;
typedef uint64_t mach_vm_size_t;

#endif
