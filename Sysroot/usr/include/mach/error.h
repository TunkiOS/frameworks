/* Mach's error codes in general: the kernel's own (<mach/kern_return.h>) and
 * those of other subsystems, which set the higher bits. */
#ifndef _SYSROOT_MACH_ERROR_H
#define _SYSROOT_MACH_ERROR_H

#include <mach/kern_return.h>

typedef kern_return_t mach_error_t;

#define ERR_SUCCESS ((mach_error_t)0)

/* A function that ends with a code. */
typedef mach_error_t (*mach_error_fn_t)(void);
#define ERR_ROUTINE_NIL ((mach_error_fn_t)0)

/* The parts of a code: the system in the highest 6 bits, its subsystem in
 * the next 12, and the error in the lowest 14. */
#define err_none ((mach_error_t)0)
#define err_system(system) ((mach_error_t)(((system) & 0x3fU) << 26))
#define err_sub(subsystem) ((int)(((subsystem) & 0xfffU) << 14))
#define err_get_system(error) (((error) >> 26) & 0x3f)
#define err_get_sub(error) (((error) >> 14) & 0xfff)
#define err_get_code(error) ((error) & 0x3fff)
#define system_emask err_system(0x3f)
#define sub_emask err_sub(0xfff)
#define code_emask 0x3fff

/* The systems: the kernel, programs, servers, messages, and a program's own. */
#define err_max_system 0x3f
#define err_kern err_system(0x0)
#define err_us err_system(0x1)
#define err_server err_system(0x2)
#define err_ipc err_system(0x3)
#define err_mach_ipc err_system(0x4)
#define err_dipc err_system(0x7)
#define err_vm err_system(0x8)
#define err_local err_system(0x3e)
#define err_ipc_compat err_system(0x3f)

/* An errno value as a code. */
#define unix_err(number) (err_kern | err_sub(3) | (number))

#endif
