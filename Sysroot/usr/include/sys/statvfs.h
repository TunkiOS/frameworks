/* A file system's size and what is free. POSIX <sys/statvfs.h>; see
 * statvfs(3). */
#ifndef _SYSROOT_SYS_STATVFS_H
#define _SYSROOT_SYS_STATVFS_H

#include <_darwin/types.h>

typedef __darwin_fsblkcnt_t fsblkcnt_t;
typedef __darwin_fsfilcnt_t fsfilcnt_t;

struct statvfs {
    unsigned long f_bsize;
    unsigned long f_frsize;
    fsblkcnt_t f_blocks;
    fsblkcnt_t f_bfree;
    fsblkcnt_t f_bavail;
    fsfilcnt_t f_files;
    fsfilcnt_t f_ffree;
    fsfilcnt_t f_favail;
    unsigned long f_fsid;
    unsigned long f_flag;
    unsigned long f_namemax;
};

/* f_flag. */
#define ST_RDONLY 0x1
#define ST_NOSUID 0x2

__BEGIN_DECLS

int statvfs(const char *_SYSROOT_RESTRICT, struct statvfs *_SYSROOT_RESTRICT);
int fstatvfs(int, struct statvfs *);

__END_DECLS

#endif
