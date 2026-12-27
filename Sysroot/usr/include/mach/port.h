/* Mach ports: the names a task has for them and the rights a name can
 * hold. */
#ifndef _SYSROOT_MACH_PORT_H
#define _SYSROOT_MACH_PORT_H

#include <mach/boolean.h>
#include <mach/vm_types.h>

/* A name in some task's space, and a port, named in the caller's. */
typedef natural_t mach_port_name_t;
typedef __darwin_mach_port_t mach_port_t;
typedef mach_port_t *mach_port_array_t;

/* A kind of right, as mach_port_allocate() and mach_port_mod_refs() take
 * it, and how many references to add or take away. */
typedef natural_t mach_port_right_t;
typedef natural_t mach_port_urefs_t;
typedef integer_t mach_port_delta_t;

/* The rights a name has, as a set, and what is counted of a port: rights,
 * messages, and how often a send right was made. */
typedef natural_t mach_port_type_t;
typedef natural_t mach_port_rights_t;
typedef natural_t mach_port_seqno_t;
typedef natural_t mach_port_msgcount_t;
typedef natural_t mach_port_mscount_t;

#define MACH_PORT_TYPE_NONE ((mach_port_type_t)0)

/* What only the one who guarded a port knows. */
#ifdef __x86_64__
typedef mach_vm_address_t mach_port_context_t;
#else
typedef vm_offset_t mach_port_context_t;
#endif

/* What mach_port_get_attributes() can be asked, and where it writes it. */
typedef int mach_port_flavor_t;
typedef integer_t *mach_port_info_t;

#define MACH_PORT_LIMITS_INFO 1
#define MACH_PORT_RECEIVE_STATUS 2

/* The state of a receive right. */
typedef struct mach_port_status {
    mach_port_rights_t mps_pset;
    mach_port_seqno_t mps_seqno;
    mach_port_mscount_t mps_mscount;
    mach_port_msgcount_t mps_qlimit;
    mach_port_msgcount_t mps_msgcount;
    mach_port_rights_t mps_sorights;
    boolean_t mps_srights;
    boolean_t mps_pdrequest;
    boolean_t mps_nsrequest;
    natural_t mps_flags;
} mach_port_status_t;

#define MACH_PORT_RIGHT_SEND ((mach_port_right_t)0)
#define MACH_PORT_RIGHT_RECEIVE ((mach_port_right_t)1)
#define MACH_PORT_RIGHT_SEND_ONCE ((mach_port_right_t)2)
#define MACH_PORT_RIGHT_PORT_SET ((mach_port_right_t)3)
#define MACH_PORT_RIGHT_DEAD_NAME ((mach_port_right_t)4)

/* The names that are no port: none, and one whose port is gone. */
#define MACH_PORT_NULL 0
#define MACH_PORT_DEAD ((mach_port_name_t)~0u)
#define MACH_PORT_VALID(name) ((name) != MACH_PORT_NULL && (name) != MACH_PORT_DEAD)

#endif
