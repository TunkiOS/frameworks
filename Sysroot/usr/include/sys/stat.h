/* What a file is: its type, permissions, owner, times and flags. POSIX
 * <sys/stat.h>; see stat(2), chmod(2), chflags(2) and utimensat(2). */
#ifndef _SYSROOT_SYS_STAT_H
#define _SYSROOT_SYS_STAT_H

#include <_darwin/filemode.h>
#include <_darwin/timespec.h>
#include <sys/types.h>

struct stat {
    dev_t st_dev;
    mode_t st_mode;
    nlink_t st_nlink;
    __darwin_ino64_t st_ino;
    uid_t st_uid;
    gid_t st_gid;
    dev_t st_rdev;
    struct timespec st_atimespec;
    struct timespec st_mtimespec;
    struct timespec st_ctimespec;
    struct timespec st_birthtimespec;
    off_t st_size;
    blkcnt_t st_blocks;
    blksize_t st_blksize;
    __uint32_t st_flags;
    __uint32_t st_gen;
    __int32_t st_lspare;
    __int64_t st_qspare[2];
};

/* The seconds of each time, under the names POSIX gave them first. */
#define st_atime st_atimespec.tv_sec
#define st_mtime st_mtimespec.tv_sec
#define st_ctime st_ctimespec.tv_sec
#define st_birthtime st_birthtimespec.tv_sec

/* The type of file a mode says it is. */
#define S_ISREG(mode) (((mode) & S_IFMT) == S_IFREG)
#define S_ISDIR(mode) (((mode) & S_IFMT) == S_IFDIR)
#define S_ISLNK(mode) (((mode) & S_IFMT) == S_IFLNK)
#define S_ISCHR(mode) (((mode) & S_IFMT) == S_IFCHR)
#define S_ISBLK(mode) (((mode) & S_IFMT) == S_IFBLK)
#define S_ISFIFO(mode) (((mode) & S_IFMT) == S_IFIFO)
#define S_ISSOCK(mode) (((mode) & S_IFMT) == S_IFSOCK)
#define S_ISWHT(mode) (((mode) & S_IFMT) == S_IFWHT)

#define ACCESSPERMS (S_IRWXU | S_IRWXG | S_IRWXO)
#define ALLPERMS (ACCESSPERMS | S_ISUID | S_ISGID | S_ISVTX)
#define DEFFILEMODE 0666
#define S_BLKSIZE 512

/* Flags of st_flags that the owner may change, but for UF_COMPRESSED, which
 * the system keeps for itself... */
#define UF_SETTABLE 0xffff
#define UF_NODUMP 0x1
#define UF_IMMUTABLE 0x2
#define UF_APPEND 0x4
#define UF_OPAQUE 0x8
#define UF_COMPRESSED 0x20
#define UF_TRACKED 0x40
#define UF_DATAVAULT 0x80
#define UF_HIDDEN 0x8000

/* ...and that only the superuser may, but for SF_DATALESS, the same. */
#define SF_SETTABLE 0x3fff0000
#define SF_SUPPORTED 0x9f0000
#define SF_SYNTHETIC 0xc0000000
#define SF_ARCHIVED 0x10000
#define SF_IMMUTABLE 0x20000
#define SF_APPEND 0x40000
#define SF_RESTRICTED 0x80000
#define SF_NOUNLINK 0x100000
#define SF_FIRMLINK 0x800000
#define SF_DATALESS 0x40000000

/* In tv_nsec: use the present time, or leave this time alone. */
#define UTIME_NOW (-1)
#define UTIME_OMIT (-2)

struct _filesec;
typedef struct _filesec *filesec_t;

__BEGIN_DECLS

int stat(const char *, struct stat *) _SYSROOT_INODE64(stat);
int lstat(const char *, struct stat *) _SYSROOT_INODE64(lstat);
int fstat(int, struct stat *) _SYSROOT_INODE64(fstat);
int fstatat(int, const char *, struct stat *, int) _SYSROOT_INODE64(fstatat);

int chmod(const char *, mode_t);
int fchmod(int, mode_t);
int fchmodat(int, const char *, mode_t, int);
int lchmod(const char *, mode_t);
mode_t umask(mode_t);

int chflags(const char *, __uint32_t);
int fchflags(int, __uint32_t);
int lchflags(const char *, __uint32_t);

int mkdir(const char *, mode_t);
int mkdirat(int, const char *, mode_t);
int mkfifo(const char *, mode_t);
int mkfifoat(int, const char *, mode_t);
int mknod(const char *, mode_t, dev_t);
int mknodat(int, const char *, mode_t, dev_t);

int futimens(int, const struct timespec[2]);
int utimensat(int, const char *, const struct timespec[2], int);

int chmodx_np(const char *, filesec_t);
int fchmodx_np(int, filesec_t);
int mkdirx_np(const char *, filesec_t);
int statx_np(const char *, struct stat *, filesec_t) _SYSROOT_INODE64(statx_np);
int fstatx_np(int, struct stat *, filesec_t) _SYSROOT_INODE64(fstatx_np);
int lstatx_np(const char *, struct stat *, filesec_t) _SYSROOT_INODE64(lstatx_np);

__END_DECLS

#endif
