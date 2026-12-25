/* Function-like macros of <mach/port.h>: size checks, and the parts of port
 * names, port types and construction flags. */
#ifndef _SYSROOT_MACROS_MACH_PORT_H_
#define _SYSROOT_MACROS_MACH_PORT_H_

/* Compile-time check that a type has the size the message format gives it.
 * Where the kernel's size or that of 32-bit programs is not the same, all of
 * them are named, and the one for the program being compiled is checked. */
#define xnu_static_assert_struct_size(name, expected_size) \
    _Static_assert(sizeof(name) == (expected_size), "unexpected size of " #name)
#define xnu_static_assert_struct_size_kernel_user(name, expected_kernel_size, expected_user_size) \
    xnu_static_assert_struct_size(name, expected_user_size)
#ifdef __LP64__
#define xnu_static_assert_struct_size_kernel_user64_user32(name, _kern_size, expected_user64_size, _u32_size) \
    xnu_static_assert_struct_size(name, expected_user64_size)
#else
#define xnu_static_assert_struct_size_kernel_user64_user32(name, _kern_size, expected_user64_size, _u32_size) \
    xnu_static_assert_struct_size(name, _u32_size)
#endif

/* Whether a name can stand for a right: neither null nor dead. */
#define MACH_PORT_VALID(name) \
    ((name) != MACH_PORT_NULL && (name) != MACH_PORT_DEAD)

/* A name holds a table index above an 8-bit generation number. The
 * generation is handed out, and taken back, in the top byte of a word. */
#define MACH_PORT_INDEX(name) ((name) >> 8)
#define MACH_PORT_GEN(name) (((name) & 0xff) << 24)
#define MACH_PORT_MAKE(index, gen) \
    (((index) << 8) | ((gen) >> 24))

/* The bit that stands for a kind of right in a set of port types. */
#define MACH_PORT_TYPE(right) ((mach_port_type_t)1 << ((mach_port_right_t)(right) + 16))

/* The port-type field of the construction flags, from its two halves of
 * three bits each. */
#define MPO_MAKE_PORT_TYPE(a, b) ((((a) & 7) << 14) | (((b) & 7) << 10))

#endif
