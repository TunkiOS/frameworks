/* Walking a tree of files. See fts(3). */
#ifndef _SYSROOT_FTS_H
#define _SYSROOT_FTS_H

#include <sys/types.h>

struct stat;
struct _ftsent;

/* A walk in progress. */
typedef struct {
    struct _ftsent *fts_cur;
    struct _ftsent *fts_child;
    struct _ftsent **fts_array;
    dev_t fts_dev;
    char *fts_path;
    int fts_rfd;
    int fts_pathlen;
    int fts_nitems;
#ifdef __BLOCKS__
    union {
        int (*fts_compar)(void);
        int (^fts_compar_b)(void);
    };
#else
    int (*fts_compar)(void);
#endif
    int fts_options;
} FTS;

/* One file of the tree. */
typedef struct _ftsent {
    struct _ftsent *fts_cycle;
    struct _ftsent *fts_parent;
    struct _ftsent *fts_link;
    long fts_number;
    void *fts_pointer;
    char *fts_accpath;
    char *fts_path;
    int fts_errno;
    int fts_symfd;
    unsigned short fts_pathlen;
    unsigned short fts_namelen;
    ino_t fts_ino;
    dev_t fts_dev;
    nlink_t fts_nlink;
    short fts_level;
    unsigned short fts_info;
    unsigned short fts_flags;
    unsigned short fts_instr;
    struct stat *fts_statp;
    char fts_name[1];
} FTSENT;

/* The level of the files the walk starts from, and of their parent. */
#define FTS_ROOTPARENTLEVEL (-1)
#define FTS_ROOTLEVEL 0

/* How to walk. */
#define FTS_COMFOLLOW 0x001
#define FTS_LOGICAL 0x002
#define FTS_NOCHDIR 0x004
#define FTS_NOSTAT 0x008
#define FTS_PHYSICAL 0x010
#define FTS_SEEDOT 0x020
#define FTS_XDEV 0x040
#define FTS_WHITEOUT 0x080
#define FTS_COMFOLLOWDIR 0x400
#define FTS_NOSTAT_TYPE 0x800
#define FTS_NAMEONLY 0x100

/* fts_info: what the file is. */
#define FTS_D 1
#define FTS_DC 2
#define FTS_DEFAULT 3
#define FTS_DNR 4
#define FTS_DOT 5
#define FTS_DP 6
#define FTS_ERR 7
#define FTS_F 8
#define FTS_INIT 9
#define FTS_NS 10
#define FTS_NSOK 11
#define FTS_SL 12
#define FTS_SLNONE 13
#define FTS_W 14

/* What fts_set() asks for. */
#define FTS_AGAIN 1
#define FTS_FOLLOW 2
#define FTS_NOINSTR 3
#define FTS_SKIP 4

__BEGIN_DECLS

FTS *fts_open(char *const *, int, int (*)(const FTSENT **, const FTSENT **)) _SYSROOT_INODE64(fts_open);
#ifdef __BLOCKS__
FTS *fts_open_b(char *const *, int, __attribute__((__noescape__)) int (^)(const FTSENT **, const FTSENT **)) _SYSROOT_INODE64(fts_open_b);
#endif
FTSENT *fts_read(FTS *) _SYSROOT_INODE64(fts_read);
FTSENT *fts_children(FTS *, int) _SYSROOT_INODE64(fts_children);
int fts_set(FTS *, FTSENT *, int) _SYSROOT_INODE64(fts_set);
int fts_close(FTS *) _SYSROOT_INODE64(fts_close);

__END_DECLS

#endif
