/* Making and releasing rights to ports in a task's space of names. */
#ifndef _SYSROOT_MACH_MACH_PORT_H
#define _SYSROOT_MACH_MACH_PORT_H

#include <mach/mach_types.h>

__BEGIN_DECLS

/* A new receive right, port set or dead name. */
extern kern_return_t mach_port_allocate(ipc_space_t space, mach_port_right_t right, mach_port_name_t *name);

/* Releases one reference to a send, send-once or dead-name right. */
extern kern_return_t mach_port_deallocate(ipc_space_t space, mach_port_name_t name);

/* Adds to or takes from the references to one kind of right. */
extern kern_return_t mach_port_mod_refs(ipc_space_t space, mach_port_name_t name, mach_port_right_t right,
                                        mach_port_delta_t delta);

/* Gives the space a right to `port`, under a name. */
extern kern_return_t mach_port_insert_right(ipc_space_t space, mach_port_name_t name, mach_port_t port,
                                            mach_msg_type_name_t disposition);

__END_DECLS

#endif
