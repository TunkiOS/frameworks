/* What <unistd.h> shares with other headers: the version of POSIX, and the
 * arguments of access(2) and lseek(2). */
#ifndef _SYSROOT_SYS_UNISTD_H
#define _SYSROOT_SYS_UNISTD_H

#include <sys/cdefs.h>

#define _POSIX_VERSION 200112L
#define _POSIX2_VERSION 200112L

/* What access() asks: is the file there, may it be run, written, read? */
#define F_OK 0
#define X_OK 1
#define W_OK 2
#define R_OK 4

#ifndef SEEK_SET
#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2
#endif
#define SEEK_HOLE 3
#define SEEK_DATA 4
#define L_SET SEEK_SET
#define L_INCR SEEK_CUR
#define L_XTND SEEK_END

#endif
