/* Function-like macros of <sys/stat.h>: the file type tests of POSIX. */
#ifndef _SYSROOT_MACROS_SYS_STAT_H_
#define _SYSROOT_MACROS_SYS_STAT_H_

/* Whether mode m is of one file type. */
#define __sysroot_isfmt(m, type) (((m) & S_IFMT) == (type))
#define S_ISBLK(m) __sysroot_isfmt(m, S_IFBLK)
#define S_ISCHR(m) __sysroot_isfmt(m, S_IFCHR)
#define S_ISDIR(m) __sysroot_isfmt(m, S_IFDIR)
#define S_ISFIFO(m) __sysroot_isfmt(m, S_IFIFO)
#define S_ISREG(m) __sysroot_isfmt(m, S_IFREG)
#define S_ISLNK(m) __sysroot_isfmt(m, S_IFLNK)
#define S_ISSOCK(m) __sysroot_isfmt(m, S_IFSOCK)
#define S_ISWHT(m) __sysroot_isfmt(m, S_IFWHT)

/* Message queues, semaphores, shared memory and typed memory have no file
 * type of their own here, so no struct stat describes one. */
#define S_TYPEISMQ(buf) (0)
#define S_TYPEISSEM(buf) (0)
#define S_TYPEISSHM(buf) (0)
#define S_TYPEISTMO(buf) (0)

#endif
