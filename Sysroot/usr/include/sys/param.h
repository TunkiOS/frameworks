/* The sizes and limits that old programs know by these names, and MIN
 * and MAX. */
#ifndef _SYSROOT_SYS_PARAM_H
#define _SYSROOT_SYS_PARAM_H

#include <limits.h>
#include <sys/signal.h>
#include <sys/syslimits.h>
#include <sys/types.h>

/* The release of BSD whose interfaces these are, as year and month. */
#define BSD 199506
#define BSD4_3 1
#define BSD4_4 1

#define MAXPATHLEN PATH_MAX
#define MAXSYMLINKS 32
#define MAXCOMLEN 16
#define MAXLOGNAME 255
#define MAXHOSTNAMELEN 256
#define MAXDOMNAMELEN 256
#define MAXINTERP 64
#define NGROUPS NGROUPS_MAX
#define NOGROUP 65535
#define NCARGS ARG_MAX
#define NOFILE 256
#define NODEV ((dev_t)-1)
#define DEV_BSIZE 512
#define MAXBSIZE 1048576

/* Numbers in the system's tables are fixed point with this many bits after
 * the point. */
#define FSHIFT 11
#define FSCALE (1 << FSHIFT)

/* The smaller and the larger. Each argument may be evaluated twice. */
#ifndef MIN
#define MIN(left, right) ((left) < (right) ? (left) : (right))
#endif
#ifndef MAX
#define MAX(left, right) ((left) > (right) ? (left) : (right))
#endif

#endif
