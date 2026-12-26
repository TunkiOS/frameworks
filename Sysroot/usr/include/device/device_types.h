/* What the calls of the kernel's device interface pass: names and paths of
 * objects in I/O Kit's registry, and data sent within the message itself. */
#ifndef _SYSROOT_DEVICE_DEVICE_TYPES_H
#define _SYSROOT_DEVICE_DEVICE_TYPES_H

#include <mach/mach_types.h>
#include <stdint.h>

/* A port that stands for an object of the kernel's. */
typedef mach_port_t io_object_t;

/* Text, with room for the zero at the end: a name, a path, and a longer
 * string that a message has in it. */
typedef char io_name_t[128];
typedef char io_string_t[512];
typedef char io_string_inband_t[4096];

/* Data: a buffer, and a structure that a message has in it. */
typedef char *io_buf_ptr_t;
typedef char io_struct_inband_t[4096];

/* Numbers a method of a user client takes or gives, up to sixteen; and what
 * says where the answer to a call that does not wait should go. */
typedef uint64_t io_user_scalar_t;
typedef uint64_t io_user_reference_t;
typedef io_user_scalar_t io_scalar_inband_t[16];
typedef io_user_scalar_t io_scalar_inband64_t[16];
typedef io_user_reference_t io_async_ref_t[8];
typedef io_user_reference_t io_async_ref64_t[8];

#endif
