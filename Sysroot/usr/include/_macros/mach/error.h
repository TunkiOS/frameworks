/* Function-like macros of <mach/error.h>: an error code's system (6 bits),
 * subsystem (12 bits) and code (14 bits). */
#ifndef _SYSROOT_MACROS_MACH_ERROR_H_
#define _SYSROOT_MACROS_MACH_ERROR_H_

/* Put a number in the system or the subsystem field. */
#define err_system(x) ((signed)((((unsigned)(x)) & 0x3f) << 26))
#define err_sub(x) (((x) & 0xfff) << 14)

/* Take one field out of an error. */
#define err_get_system(err) (((err) >> 26) & 0x3f)
#define err_get_sub(err) (((err) >> 14) & 0xfff)
#define err_get_code(err) ((err) & 0x3fff)

/* An errno value as a Mach error: the kernel system's subsystem 3. */
#define unix_err(errno) (err_kern | err_sub(3) | (errno))

#endif
