/* What the kernel knows about a process. */
#ifndef _SYSROOT_LIBPROC_H
#define _SYSROOT_LIBPROC_H

#include <_darwin/types.h>
#include <mach/machine.h>
#include <stdint.h>

typedef __darwin_uuid_t uuid_t;

__BEGIN_DECLS

/* Copies a process's name and gives its length, or 0 for a failure. */
int proc_name(int pid, void *name, uint32_t size);

__END_DECLS

#endif
