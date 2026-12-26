/* Memory in a task's address space: getting, mapping, copying and releasing
 * whole pages of it. */
#ifndef _SYSROOT_MACH_VM_MAP_H
#define _SYSROOT_MACH_VM_MAP_H

#include <mach/mach_types.h>

__BEGIN_DECLS

/* New memory, zeroed, and its release. */
extern kern_return_t vm_allocate(vm_map_t space, vm_address_t *address, vm_size_t size, int flags);
extern kern_return_t vm_deallocate(vm_map_t space, vm_address_t address, vm_size_t size);

/* Sets what may be done with it, or, with `maximum`, what may be allowed. */
extern kern_return_t vm_protect(vm_map_t space, vm_address_t address, vm_size_t size, boolean_t maximum,
                                vm_prot_t protection);

/* Copies within the space; the pages are shared until one is written. */
extern kern_return_t vm_copy(vm_map_t space, vm_address_t source, vm_size_t size, vm_address_t destination);

/* Maps an object's memory, or a region some space already has. */
extern kern_return_t vm_map(vm_map_t space, vm_address_t *address, vm_size_t size, vm_address_t mask, int flags,
                            mem_entry_name_port_t object, vm_offset_t offset, boolean_t copy, vm_prot_t protection,
                            vm_prot_t maximum, vm_inherit_t inheritance);
extern kern_return_t vm_remap(vm_map_t space, vm_address_t *address, vm_size_t size, vm_address_t mask, int flags,
                              vm_map_t source_space, vm_address_t source, boolean_t copy, vm_prot_t *protection,
                              vm_prot_t *maximum, vm_inherit_t inheritance);

/* An object for a region, which vm_map() maps elsewhere. */
extern kern_return_t mach_make_memory_entry_64(vm_map_t space, memory_object_size_t *size,
                                               memory_object_offset_t offset, vm_prot_t permission,
                                               mach_port_t *object, mem_entry_name_port_t parent);

__END_DECLS

#endif
