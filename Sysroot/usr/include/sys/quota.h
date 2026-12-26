/* Limits on the space each user and group may take. See quotactl(2). */
#ifndef _SYSROOT_SYS_QUOTA_H
#define _SYSROOT_SYS_QUOTA_H

#include <sys/types.h>

/* Whose quota: the low byte of a command. */
#define USRQUOTA 0
#define GRPQUOTA 1
#define MAXQUOTAS 2

/* What to do: the rest of it. */
#define SUBCMDMASK 0x00ff
#define SUBCMDSHIFT 8
#define QCMD(command, type) (((type) & SUBCMDMASK) | (command) << SUBCMDSHIFT)
#define Q_QUOTAON 0x0100
#define Q_QUOTAOFF 0x0200
#define Q_GETQUOTA 0x0300
#define Q_SETQUOTA 0x0400
#define Q_SETUSE 0x0500
#define Q_SYNC 0x0600
#define Q_QUOTASTAT 0x0700

/* The limits and what is in use, in bytes and in files, and when the time
 * over a soft limit runs out. */
struct dqblk {
    u_int64_t dqb_bhardlimit;
    u_int64_t dqb_bsoftlimit;
    u_int64_t dqb_curbytes;
    u_int32_t dqb_ihardlimit;
    u_int32_t dqb_isoftlimit;
    u_int32_t dqb_curinodes;
    u_int32_t dqb_btime;
    u_int32_t dqb_itime;
    u_int32_t dqb_id;
    u_int32_t dqb_spare[4];
};

__BEGIN_DECLS

int quotactl(const char *, int, int, caddr_t);

__END_DECLS

#endif
