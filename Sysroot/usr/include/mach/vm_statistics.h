/* The flags of vm_allocate() and vm_map(), and the tags that say in vmmap(1)
 * what a region of memory is for. A tag goes into the flags' top byte, or is
 * mmap(2)'s descriptor for an anonymous mapping. */
#ifndef _SYSROOT_MACH_VM_STATISTICS_H
#define _SYSROOT_MACH_VM_STATISTICS_H

/* Where the memory goes: at the address given, or anywhere. */
#define VM_FLAGS_FIXED 0x0000
#define VM_FLAGS_ANYWHERE 0x0001
#define VM_FLAGS_PURGABLE 0x0002
#define VM_FLAGS_OVERWRITE 0x4000

#define VM_MAKE_TAG(tag) ((tag) << 24)

#define VM_MEMORY_MALLOC 1
#define VM_MEMORY_SWIFT_RUNTIME 82
#define VM_MEMORY_SWIFT_METADATA 83

/* For programs to use as they like: 1 to 16. */
#define VM_MEMORY_APPLICATION_SPECIFIC_1 240
#define VM_MEMORY_APPLICATION_SPECIFIC_16 255

#endif
