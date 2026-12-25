/* Function-like macro of <mach/vm_types.h>. */
#ifndef _SYSROOT_MACROS_MACH_VM_TYPES_H_
#define _SYSROOT_MACROS_MACH_VM_TYPES_H_

/* An error of the virtual memory system's deferred-reclaim subsystem. */
#define err_vm_reclaim(e) (err_vm | err_sub(1) | (e))

#endif
