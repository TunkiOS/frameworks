/* What this system allows, as sysconf(3), pathconf(2) and getconf(1) report
 * it. <limits.h> includes this. */
#ifndef _SYSROOT_SYS_SYSLIMITS_H
#define _SYSROOT_SYS_SYSLIMITS_H

/* Processes and users. */
#define ARG_MAX (1024 * 1024)
#define CHILD_MAX 266
#define OPEN_MAX 10240
#define NGROUPS_MAX 16
#define GID_MAX 2147483647U
#define UID_MAX 2147483647U
#define NZERO 20

/* Files, paths, pipes and terminals. */
#define LINK_MAX 32767
#define NAME_MAX 255
#define PATH_MAX 1024
#define PIPE_BUF 512
#define MAX_CANON 1024
#define MAX_INPUT 1024

/* Utilities: bc(1), collation, expr(1), lines and regular expressions. */
#define BC_BASE_MAX 99
#define BC_DIM_MAX 2048
#define BC_SCALE_MAX 99
#define BC_STRING_MAX 1000
#define CHARCLASS_NAME_MAX 14
#define COLL_WEIGHTS_MAX 2
#define EQUIV_CLASS_MAX 2
#define EXPR_NEST_MAX 32
#define LINE_MAX 2048
#define RE_DUP_MAX 255

#endif
