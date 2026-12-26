/* Reading directories. POSIX <dirent.h>; see opendir(3) and scandir(3). */
#ifndef _SYSROOT_DIRENT_H
#define _SYSROOT_DIRENT_H

#include <_darwin/pthread.h>
#include <sys/dirent.h>

typedef __darwin_size_t size_t;
typedef __darwin_ssize_t ssize_t;
typedef __darwin_off_t off_t;

/* An open directory. The members are the library's; a program only passes
 * the pointer around. */
struct _telldir;
typedef struct {
    int __dd_fd;
    long __dd_loc;
    long __dd_size;
    char *__dd_buf;
    int __dd_len;
    long __dd_seek;
    long __dd_rewind;
    int __dd_flags;
    __darwin_pthread_mutex_t __dd_lock;
    struct _telldir *__dd_td;
} DIR;

__BEGIN_DECLS

DIR *opendir(const char *) _SYSROOT_INODE64(opendir);
DIR *fdopendir(int) _SYSROOT_INODE64(fdopendir);
int closedir(DIR *);
int dirfd(DIR *);
struct dirent *readdir(DIR *) _SYSROOT_INODE64(readdir);
int readdir_r(DIR *, struct dirent *, struct dirent **) _SYSROOT_INODE64(readdir_r);
void rewinddir(DIR *) _SYSROOT_INODE64(rewinddir);
void seekdir(DIR *, long) _SYSROOT_INODE64(seekdir);
long telldir(DIR *) _SYSROOT_INODE64(telldir);

int alphasort(const struct dirent **, const struct dirent **) _SYSROOT_INODE64(alphasort);
int scandir(const char *, struct dirent ***, int (*)(const struct dirent *),
            int (*)(const struct dirent **, const struct dirent **)) _SYSROOT_INODE64(scandir);

__END_DECLS

#endif
