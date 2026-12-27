/* What the system knows of its processes. */
#ifndef _SYSROOT_LIBPROC_H
#define _SYSROOT_LIBPROC_H

#include <_darwin/types.h>
#include <mach/machine.h>
#include <stdint.h>
#include <sys/cdefs.h>
#include <sys/param.h>
#include <sys/proc_info.h>
#include <sys/types.h>

typedef __darwin_uuid_t uuid_t;

/* The longest path proc_pidpath writes. */
#define PROC_PIDPATHINFO_MAXSIZE (4 * MAXPATHLEN)

__BEGIN_DECLS
/* Which processes there are: the bytes or, from the second on, the identifiers written. */
int proc_listpids(uint32_t type, uint32_t typeinfo, void *buffer, int buffersize);
int proc_listallpids(void *buffer, int buffersize);
int proc_listpgrppids(pid_t pgrpid, void *buffer, int buffersize);
int proc_listchildpids(pid_t ppid, void *buffer, int buffersize);
/* What one is: the bytes written, for a flavor of sys/proc_info.h. */
int proc_pidinfo(int pid, int flavor, uint64_t arg, void *buffer, int buffersize);
int proc_name(int pid, void *buffer, uint32_t buffersize);
int proc_pidpath(int pid, void *buffer, uint32_t buffersize);
int proc_regionfilename(int pid, uint64_t address, void *buffer, uint32_t buffersize);
int proc_libversion(int *major, int *minor);
__END_DECLS

#endif
