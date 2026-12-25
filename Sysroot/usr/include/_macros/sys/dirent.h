/* Function-like macros of <sys/dirent.h>: directory entry types and file
 * modes. */
#ifndef _SYSROOT_MACROS_SYS_DIRENT_H_
#define _SYSROOT_MACROS_SYS_DIRENT_H_

/* A DT_ value is the file type field of a mode, moved down 12 bits. */
#define IFTODT(mode) (((mode) & 0170000) >> 12)
#define DTTOIF(dirtype) ((dirtype) << 12)

#endif
