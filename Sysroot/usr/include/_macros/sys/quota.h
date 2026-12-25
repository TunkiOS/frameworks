/* Function-like macros of <sys/quota.h>: quotactl(2) commands and the
 * layout of a quota file. */
#ifndef _SYSROOT_MACROS_SYS_QUOTA_H_
#define _SYSROOT_MACROS_SYS_QUOTA_H_

/* A command for quotactl(2): what to do, and for which kind of quota. */
#define QCMD(cmd, type) (((cmd) << SUBCMDSHIFT) | ((type) & SUBCMDMASK))

/* Where record number index starts: the records follow the file's header. */
#define dqoffset(index) \
    ((off_t)(sizeof(struct dqfilehdr) + (index) * sizeof(struct dqblk)))

#endif
