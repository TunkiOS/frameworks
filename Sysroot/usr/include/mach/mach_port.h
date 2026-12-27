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

/* Takes a right of the space out of it, to the caller's. */
extern kern_return_t mach_port_extract_right(ipc_space_t space, mach_port_name_t name, mach_msg_type_name_t disposition,
                                             mach_port_t *port, mach_msg_type_name_t *right);

/* What is known of a receive right, `count` integers of it, and the count its
 * send rights are numbered from. */
extern kern_return_t mach_port_get_attributes(ipc_space_read_t space, mach_port_name_t name, mach_port_flavor_t flavor,
                                              mach_port_info_t info, mach_msg_type_number_t *count);
extern kern_return_t mach_port_set_mscount(ipc_space_t space, mach_port_name_t name, mach_port_mscount_t count);

/* Guards a receive right with a value, which has to be given to take the
 * guard off, or to destroy the right. A strict one keeps the right in the space. */
extern kern_return_t mach_port_guard(ipc_space_t space, mach_port_name_t name, mach_port_context_t guard, boolean_t strict);
extern kern_return_t mach_port_unguard(ipc_space_t space, mach_port_name_t name, mach_port_context_t guard);
extern kern_return_t mach_port_destruct(ipc_space_t space, mach_port_name_t name, mach_port_delta_t sends, mach_port_context_t guard);

__END_DECLS

#endif
