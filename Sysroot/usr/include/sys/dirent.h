/* An entry of a directory. POSIX <dirent.h>; see dir(5). */
#ifndef _SYSROOT_SYS_DIRENT_H
#define _SYSROOT_SYS_DIRENT_H

#include <_darwin/types.h>

typedef __darwin_ino_t ino_t;

struct dirent {
    __uint64_t d_ino;
    __uint64_t d_seekoff;
    __uint16_t d_reclen;
    __uint16_t d_namlen;
    __uint8_t d_type;
    char d_name[1024];
};
#define d_fileno d_ino

/* d_type: the file type bits of a mode, moved down to four bits. */
#define DT_UNKNOWN 0
#define DT_FIFO 1
#define DT_CHR 2
#define DT_DIR 4
#define DT_BLK 6
#define DT_REG 8
#define DT_LNK 10
#define DT_SOCK 12
#define DT_WHT 14
#define DTTOIF(type) ((type) << 12)
#define IFTODT(mode) (((mode) >> 12) & 15)

#endif
