/* What may be done with memory: a set of these bits. mmap(2)'s PROT_ values
 * are the same. */
#ifndef _SYSROOT_MACH_VM_PROT_H
#define _SYSROOT_MACH_VM_PROT_H

typedef int vm_prot_t;

#define VM_PROT_NONE ((vm_prot_t)0)
#define VM_PROT_READ ((vm_prot_t)1)
#define VM_PROT_WRITE ((vm_prot_t)2)
#define VM_PROT_EXECUTE ((vm_prot_t)4)
#define VM_PROT_DEFAULT (VM_PROT_READ | VM_PROT_WRITE)
#define VM_PROT_ALL (VM_PROT_DEFAULT | VM_PROT_EXECUTE)

/* Make a private copy rather than write to shared memory. */
#define VM_PROT_COPY ((vm_prot_t)16)

#endif
