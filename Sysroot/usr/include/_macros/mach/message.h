/* Function-like macros of <mach/message.h>: the fields of a header's bits,
 * message rounding, right dispositions and trailer requests. */
#ifndef _SYSROOT_MACROS_MACH_MESSAGE_H_
#define _SYSROOT_MACROS_MACH_MESSAGE_H_

/* The header's bits, put together from port dispositions, a voucher
 * disposition and the flags that are none of them. */
#define MACH_MSGH_BITS(remote, local) ((remote) | ((local) << 8))
#define MACH_MSGH_BITS_SET_PORTS(remote, local, voucher) \
    (((remote) & MACH_MSGH_BITS_REMOTE_MASK) | \
     (((local) << 8) & MACH_MSGH_BITS_LOCAL_MASK) | \
     (((voucher) << 16) & MACH_MSGH_BITS_VOUCHER_MASK))
#define MACH_MSGH_BITS_SET(remote, local, voucher, other) \
    (MACH_MSGH_BITS_SET_PORTS(remote, local, voucher) | MACH_MSGH_BITS_OTHER(other))

/* One field of the header's bits, moved down to bit 0. */
#define MACH_MSGH_BITS_REMOTE(bits) ((bits) & MACH_MSGH_BITS_REMOTE_MASK)
#define MACH_MSGH_BITS_LOCAL(bits) (((bits) & MACH_MSGH_BITS_LOCAL_MASK) >> 8)
#define MACH_MSGH_BITS_VOUCHER(bits) (((bits) & MACH_MSGH_BITS_VOUCHER_MASK) >> 16)

/* All the dispositions, or all the rest, left in place. */
#define MACH_MSGH_BITS_PORTS(bits) ((bits) & MACH_MSGH_BITS_PORTS_MASK)
#define MACH_MSGH_BITS_OTHER(bits) ((bits) & ~MACH_MSGH_BITS_PORTS_MASK)

/* Tests of one field or flag. */
#define MACH_MSGH_BITS_HAS_REMOTE(bits) (MACH_MSGH_BITS_REMOTE(bits) != MACH_MSGH_BITS_ZERO)
#define MACH_MSGH_BITS_HAS_LOCAL(bits) (MACH_MSGH_BITS_LOCAL(bits) != MACH_MSGH_BITS_ZERO)
#define MACH_MSGH_BITS_HAS_VOUCHER(bits) (MACH_MSGH_BITS_VOUCHER(bits) != MACH_MSGH_BITS_ZERO)
#define MACH_MSGH_BITS_IS_COMPLEX(bits) (((bits) & MACH_MSGH_BITS_COMPLEX) != 0)
#define MACH_MSGH_BITS_RAISED_IMPORTANCE(bits) (((bits) & MACH_MSGH_BITS_RAISEIMP) != 0)
#define MACH_MSGH_BITS_HOLDS_IMPORTANCE_ASSERTION(bits) (((bits) & MACH_MSGH_BITS_IMPHOLDASRT) != 0)

/* A message size rounded up to a whole number of naturals. */
#define round_msg(x) \
    (((mach_msg_size_t)(x) + sizeof(natural_t) - 1) / sizeof(natural_t) * sizeof(natural_t))

/* Whether a disposition carries a port right at all; one that is not a
 * receive right (send-once ones count as send ones too); a send-once right;
 * and one that moves a right the sender holds. */
#define MACH_MSG_TYPE_PORT_ANY(x) \
    ((x) >= MACH_MSG_TYPE_MOVE_RECEIVE && (x) <= MACH_MSG_TYPE_MAKE_SEND_ONCE)
#define MACH_MSG_TYPE_PORT_ANY_SEND(x) \
    ((x) >= MACH_MSG_TYPE_MOVE_SEND && (x) <= MACH_MSG_TYPE_MAKE_SEND_ONCE)
#define MACH_MSG_TYPE_PORT_ANY_SEND_ONCE(x) \
    ((x) == MACH_MSG_TYPE_MOVE_SEND_ONCE || (x) == MACH_MSG_TYPE_MAKE_SEND_ONCE)
#define MACH_MSG_TYPE_PORT_ANY_RIGHT(x) \
    ((x) >= MACH_MSG_TYPE_MOVE_RECEIVE && (x) <= MACH_MSG_TYPE_MOVE_SEND_ONCE)

/* The trailer a receiver asks for: its format and the last element wanted,
 * four bits each at the top of the receive options. */
#define MACH_RCV_TRAILER_TYPE(x) (((x) & 0xf) << 28)
#define MACH_RCV_TRAILER_ELEMENTS(x) (((x) & 0xf) << 24)
#define GET_RCV_ELEMENTS(y) (((y) >> 24) & 0xf)

/* The size of the trailer that a set of receive options asks for. */
#define __sysroot_trailer_up_to(y, element) (GET_RCV_ELEMENTS(y) == (element))
#define REQUESTED_TRAILER_SIZE_NATIVE(y) \
    ((mach_msg_trailer_size_t)( \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_NULL) ? sizeof(mach_msg_trailer_t) : \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_SEQNO) ? sizeof(mach_msg_seqno_trailer_t) : \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_SENDER) ? sizeof(mach_msg_security_trailer_t) : \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_AUDIT) ? sizeof(mach_msg_audit_trailer_t) : \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_CTX) ? sizeof(mach_msg_context_trailer_t) : \
        __sysroot_trailer_up_to(y, MACH_RCV_TRAILER_AV) ? sizeof(mach_msg_mac_trailer_t) : \
        sizeof(mach_msg_max_trailer_t)))
#define REQUESTED_TRAILER_SIZE(y) REQUESTED_TRAILER_SIZE_NATIVE(y)

#endif
