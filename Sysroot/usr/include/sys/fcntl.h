/* Flags and commands for descriptors, and the functions that take them.
 * POSIX <fcntl.h>; see open(2), fcntl(2) and flock(2). */
#ifndef _SYSROOT_SYS_FCNTL_H
#define _SYSROOT_SYS_FCNTL_H

#include <_darwin/filemode.h>
#include <_darwin/timespec.h>

typedef __darwin_mode_t mode_t;
typedef __darwin_off_t off_t;
typedef __darwin_pid_t pid_t;
typedef __darwin_size_t size_t;

/* How a file is opened: one access mode... */
#define O_RDONLY 0
#define O_WRONLY 1
#define O_RDWR 2
#define O_ACCMODE 3
#define O_EXEC 0x40000000
#define O_SEARCH (O_EXEC | O_DIRECTORY)
#define FREAD 1
#define FWRITE 2

/* ...what to do if the file is or is not there... */
#define O_CREAT 0x200
#define O_EXCL 0x800
#define O_TRUNC 0x400
#define O_DIRECTORY 0x100000
#define O_SYMLINK 0x200000
#define O_NOFOLLOW 0x100
#define O_NOFOLLOW_ANY 0x20000000
#define O_NOCTTY 0x20000

/* ...and how the descriptor behaves. */
#define O_APPEND 0x8
#define O_NONBLOCK 0x4
#define O_NDELAY O_NONBLOCK
#define O_ASYNC 0x40
#define O_SYNC 0x80
#define O_FSYNC O_SYNC
#define O_DSYNC 0x400000
#define O_SHLOCK 0x10
#define O_EXLOCK 0x20
#define O_EVTONLY 0x8000
#define O_CLOEXEC 0x1000000
#define O_CLOFORK 0x8000000

/* The older names that fcntl(2)'s status flags have. */
#define FAPPEND O_APPEND
#define FASYNC O_ASYNC
#define FFSYNC O_FSYNC
#define FFDSYNC O_DSYNC
#define FNONBLOCK O_NONBLOCK
#define FNDELAY O_NONBLOCK

/* For the functions whose names end in "at". */
#define AT_FDCWD (-2)
#define AT_EACCESS 0x10
#define AT_SYMLINK_NOFOLLOW 0x20
#define AT_SYMLINK_FOLLOW 0x40
#define AT_REMOVEDIR 0x80
#define AT_REALDEV 0x200
#define AT_FDONLY 0x400
#define AT_SYMLINK_NOFOLLOW_ANY 0x800
#define AT_RESOLVE_BENEATH 0x2000
#define AT_NODELETEBUSY 0x4000
#define AT_UNIQUE 0x8000

/* Commands of fcntl(2): descriptors and their flags. */
#define F_DUPFD 0
#define F_DUPFD_CLOEXEC 67
#define F_GETFD 1
#define F_SETFD 2
#define F_GETFL 3
#define F_SETFL 4
#define F_GETOWN 5
#define F_SETOWN 6
#define F_SETNOSIGPIPE 73
#define F_GETNOSIGPIPE 74
#define FD_CLOEXEC 1

/* Record locks, owned by the process or by the open file. */
#define F_GETLK 7
#define F_SETLK 8
#define F_SETLKW 9
#define F_OFD_SETLK 90
#define F_OFD_SETLKW 91
#define F_OFD_GETLK 92
#define F_RDLCK 1
#define F_UNLCK 2
#define F_WRLCK 3

/* Storage, caching and where the file is. */
#define F_PREALLOCATE 42
#define F_PUNCHHOLE 99
#define F_RDADVISE 44
#define F_RDAHEAD 45
#define F_NOCACHE 48
#define F_LOG2PHYS 49
#define F_LOG2PHYS_EXT 65
#define F_FULLFSYNC 51
#define F_BARRIERFSYNC 85
#define F_GETPATH 50
#define F_GETPATH_NOFIRMLINK 102
#define F_GETPROTECTIONCLASS 63
#define F_SETPROTECTIONCLASS 64

/* Values of fstore_t's fst_flags and fst_posmode. */
#define F_ALLOCATECONTIG 0x2
#define F_ALLOCATEALL 0x4
#define F_ALLOCATEPERSIST 0x8
#define F_PEOFPOSMODE 3
#define F_VOLPOSMODE 4

/* Operations of flock(2). */
#define LOCK_SH 1
#define LOCK_EX 2
#define LOCK_NB 4
#define LOCK_UN 8

/* What l_whence and lseek(2) count from. */
#ifndef SEEK_SET
#define SEEK_SET 0
#define SEEK_CUR 1
#define SEEK_END 2
#endif

struct flock {
    off_t l_start;
    off_t l_len;
    pid_t l_pid;
    short l_type;
    short l_whence;
};

/* F_PREALLOCATE's argument. */
typedef struct fstore {
    unsigned int fst_flags;
    int fst_posmode;
    off_t fst_offset;
    off_t fst_length;
    off_t fst_bytesalloc;
} fstore_t;

/* F_PUNCHHOLE's argument. */
typedef struct fpunchhole {
    unsigned int fp_flags;
    unsigned int reserved;
    off_t fp_offset;
    off_t fp_length;
} fpunchhole_t;

/* What F_LOG2PHYS and F_LOG2PHYS_EXT fill in: where on the device an offset
 * of the file is, and for how many bytes on. */
#pragma pack(push, 4)
struct log2phys {
    unsigned int l2p_flags;
    off_t l2p_contigbytes;
    off_t l2p_devoffset;
};
#pragma pack(pop)

/* F_RDADVISE's argument. */
struct radvisory {
    off_t ra_offset;
    int ra_count;
};

/* A file's owner, permissions and access list, for the "x_np" functions. */
struct _filesec;
typedef struct _filesec *filesec_t;
typedef enum {
    FILESEC_OWNER = 1,
    FILESEC_GROUP,
    FILESEC_UUID,
    FILESEC_MODE,
    FILESEC_ACL,
    FILESEC_GRPUUID,
    FILESEC_ACL_RAW = 100,
    FILESEC_ACL_ALLOCSIZE
} filesec_property_t;

__BEGIN_DECLS

int open(const char *, int, ...);
int openat(int, const char *, int, ...);
int creat(const char *, mode_t);
int fcntl(int, int, ...);
int flock(int, int);

int open_dprotected_np(const char *, int, int, int, ...);
int openat_dprotected_np(int, const char *, int, int, int, ...);
int openx_np(const char *, int, filesec_t);

filesec_t filesec_init(void);
filesec_t filesec_dup(filesec_t);
void filesec_free(filesec_t);
int filesec_get_property(filesec_t, filesec_property_t, void *);
int filesec_set_property(filesec_t, filesec_property_t, const void *);
int filesec_query_property(filesec_t, filesec_property_t, int *);

__END_DECLS

#endif
