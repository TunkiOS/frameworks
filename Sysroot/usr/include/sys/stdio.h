/* Renaming files by directory, by exchange or only if nothing is lost. See
 * rename(2). <stdio.h> includes this. */
#ifndef _SYSROOT_SYS_STDIO_H
#define _SYSROOT_SYS_STDIO_H

#include <sys/cdefs.h>

#define RENAME_SECLUDE 0x00000001
#define RENAME_SWAP 0x00000002
#define RENAME_EXCL 0x00000004
#define RENAME_NOFOLLOW_ANY 0x00000010

__BEGIN_DECLS

int renameat(int, const char *, int, const char *);
int renamex_np(const char *, const char *, unsigned int);
int renameatx_np(int, const char *, int, const char *, unsigned int);

__END_DECLS

#endif
