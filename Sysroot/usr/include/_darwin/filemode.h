/* The file type and permission bits of a mode_t, for <sys/stat.h> and
 * <fcntl.h>. The values are octal, as chmod(2) and stat(2) give them. */
#ifndef _SYSROOT_FILEMODE_H
#define _SYSROOT_FILEMODE_H

/* The type of a file, under the mask S_IFMT. */
#define S_IFMT 0170000
#define S_IFIFO 0010000
#define S_IFCHR 0020000
#define S_IFDIR 0040000
#define S_IFBLK 0060000
#define S_IFREG 0100000
#define S_IFLNK 0120000
#define S_IFSOCK 0140000
#define S_IFWHT 0160000

/* Read, write and execute for the owner, the group and everybody else. */
#define S_IRUSR 0400
#define S_IWUSR 0200
#define S_IXUSR 0100
#define S_IRWXU 0700
#define S_IRGRP 0040
#define S_IWGRP 0020
#define S_IXGRP 0010
#define S_IRWXG 0070
#define S_IROTH 0004
#define S_IWOTH 0002
#define S_IXOTH 0001
#define S_IRWXO 0007

/* Set user, set group and sticky. */
#define S_ISUID 04000
#define S_ISGID 02000
#define S_ISVTX 01000

/* The older names. */
#define S_ISTXT S_ISVTX
#define S_IREAD S_IRUSR
#define S_IWRITE S_IWUSR
#define S_IEXEC S_IXUSR

#endif
