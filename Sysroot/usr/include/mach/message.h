/* Mach messages: the header each begins with, mach_msg(), which sends and
 * receives them, and the audit token that says who sent one. */
#ifndef _SYSROOT_MACH_MESSAGE_H
#define _SYSROOT_MACH_MESSAGE_H

#include <mach/kern_return.h>
#include <mach/port.h>

typedef unsigned int mach_msg_bits_t;
typedef natural_t mach_msg_size_t;
typedef integer_t mach_msg_id_t;
typedef natural_t mach_msg_type_number_t;
typedef natural_t mach_msg_timeout_t;
typedef integer_t mach_msg_option_t;
typedef kern_return_t mach_msg_return_t;

typedef struct {
    mach_msg_bits_t msgh_bits;
    mach_msg_size_t msgh_size;
    mach_port_t msgh_remote_port;
    mach_port_t msgh_local_port;
    mach_port_name_t msgh_voucher_port;
    mach_msg_id_t msgh_id;
} mach_msg_header_t;

/* What happens to a right that a message carries: it moves, is copied, or is
 * made from the receive right. */
typedef unsigned int mach_msg_type_name_t;

#define MACH_MSG_TYPE_MOVE_RECEIVE 16
#define MACH_MSG_TYPE_MOVE_SEND 17
#define MACH_MSG_TYPE_MOVE_SEND_ONCE 18
#define MACH_MSG_TYPE_COPY_SEND 19
#define MACH_MSG_TYPE_MAKE_SEND 20
#define MACH_MSG_TYPE_MAKE_SEND_ONCE 21

/* A message that carries more than bytes (MACH_MSGH_BITS_COMPLEX) has, after
 * its header, a count of descriptors and then the descriptors: a port, memory
 * that is elsewhere in the sender, or an array of ports there. Each says in
 * its last eight bits which of them it is. */
typedef unsigned int mach_msg_descriptor_type_t;
typedef unsigned int mach_msg_copy_options_t;

#define MACH_MSGH_BITS_COMPLEX 0x80000000U

#define MACH_MSG_PORT_DESCRIPTOR 0
#define MACH_MSG_OOL_DESCRIPTOR 1
#define MACH_MSG_OOL_PORTS_DESCRIPTOR 2
#define MACH_MSG_OOL_VOLATILE_DESCRIPTOR 3

#define MACH_MSG_PHYSICAL_COPY 0
#define MACH_MSG_VIRTUAL_COPY 1
#define MACH_MSG_ALLOCATE 2

#pragma pack(push, 4)

typedef struct {
    mach_msg_size_t msgh_descriptor_count;
} mach_msg_body_t;

typedef struct {
    mach_msg_header_t header;
    mach_msg_body_t body;
} mach_msg_base_t;

typedef struct {
    mach_port_t name;
    mach_msg_size_t pad1;
    unsigned int pad2 : 16;
    mach_msg_type_name_t disposition : 8;
    mach_msg_descriptor_type_t type : 8;
} mach_msg_port_descriptor_t;

typedef struct {
    void *address;
    boolean_t deallocate : 8;
    mach_msg_copy_options_t copy : 8;
    unsigned int pad1 : 8;
    mach_msg_descriptor_type_t type : 8;
    mach_msg_size_t size;
} mach_msg_ool_descriptor_t;

typedef struct {
    void *address;
    boolean_t deallocate : 8;
    mach_msg_copy_options_t copy : 8;
    mach_msg_type_name_t disposition : 8;
    mach_msg_descriptor_type_t type : 8;
    mach_msg_size_t count;
} mach_msg_ool_ports_descriptor_t;

#pragma pack(pop)

/* What the kernel puts after a message it delivers: the trailer's kind, and
 * its size in bytes. */
typedef unsigned int mach_msg_trailer_type_t;
typedef unsigned int mach_msg_trailer_size_t;

typedef struct {
    mach_msg_trailer_type_t msgh_trailer_type;
    mach_msg_trailer_size_t msgh_trailer_size;
} mach_msg_trailer_t;

/* mach_msg()'s options, and its results that are not errors in themselves. */
#define MACH_SEND_MSG 0x00000001
#define MACH_RCV_MSG 0x00000002
#define MACH_SEND_TIMEOUT 0x00000010
#define MACH_RCV_TIMEOUT 0x00000100
#define MACH_MSG_TIMEOUT_NONE ((mach_msg_timeout_t)0)
#define MACH_MSG_SUCCESS 0x00000000
#define MACH_SEND_TIMED_OUT 0x10000004
#define MACH_RCV_TIMED_OUT 0x10004003

/* A sender's identity, in a form only the security libraries read. */
typedef struct {
    unsigned int val[8];
} audit_token_t;

#define KERNEL_AUDIT_TOKEN_VALUE {{0, 0, 0, 0, 0, 0, 0, 0}}
#define INVALID_AUDIT_TOKEN_VALUE {{~0u, ~0u, ~0u, ~0u, ~0u, ~0u, ~0u, ~0u}}

__BEGIN_DECLS

extern mach_msg_return_t mach_msg(mach_msg_header_t *message, mach_msg_option_t options, mach_msg_size_t send_size,
                                  mach_msg_size_t receive_limit, mach_port_name_t receive_name,
                                  mach_msg_timeout_t milliseconds, mach_port_name_t notify);

__END_DECLS

#endif
