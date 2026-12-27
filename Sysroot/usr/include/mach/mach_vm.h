/* The calls of <mach/vm_map.h> for a task whose addresses may be wider than
 * the caller's, and what is known of a region. */
#ifndef _SYSROOT_MACH_MACH_VM_H
#define _SYSROOT_MACH_MACH_VM_H

#include <mach/mach_init.h>
#include <mach/mach_types.h>
#include <mach/vm_region.h>

__BEGIN_DECLS

extern kern_return_t mach_vm_allocate(vm_map_t space, mach_vm_address_t *address, mach_vm_size_t size, int flags);
extern kern_return_t mach_vm_deallocate(vm_map_t space, mach_vm_address_t address, mach_vm_size_t size);

/* Copies memory out of another task into the caller's own. */
extern kern_return_t mach_vm_read_overwrite(vm_map_read_t space, mach_vm_address_t source, mach_vm_size_t size,
                                            mach_vm_address_t destination, mach_vm_size_t *copied);

/* The first region at or after an address. `count` is the size of `info` in
 * words, on the way in and out. */
extern kern_return_t mach_vm_region(vm_map_read_t space, mach_vm_address_t *address, mach_vm_size_t *size,
                                    vm_region_flavor_t flavor, vm_region_info_t info, mach_msg_type_number_t *count,
                                    mach_port_t *object);

__END_DECLS

#endif
