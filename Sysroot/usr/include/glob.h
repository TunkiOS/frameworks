/* Finding files by pattern. POSIX <glob.h>; see glob(3). */
#ifndef _SYSROOT_GLOB_H
#define _SYSROOT_GLOB_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;

struct dirent;
struct stat;

/* The paths found, and the caller's own functions for GLOB_ALTDIRFUNC and
 * its block for GLOB_ERR. */
typedef struct {
    size_t gl_pathc;
    int gl_matchc;
    size_t gl_offs;
    int gl_flags;
    char **gl_pathv;
#ifdef __BLOCKS__
    union {
        int (*gl_errfunc)(const char *, int);
        int (^gl_errblk)(const char *, int);
    };
#else
    int (*gl_errfunc)(const char *, int);
#endif
    void (*gl_closedir)(void *);
    struct dirent *(*gl_readdir)(void *);
    void *(*gl_opendir)(const char *);
    int (*gl_lstat)(const char *, struct stat *);
    int (*gl_stat)(const char *, struct stat *);
} glob_t;

/* How to search. */
#define GLOB_APPEND 0x0001
#define GLOB_DOOFFS 0x0002
#define GLOB_ERR 0x0004
#define GLOB_MARK 0x0008
#define GLOB_NOCHECK 0x0010
#define GLOB_NOSORT 0x0020
#define GLOB_NOESCAPE 0x2000
#define GLOB_ALTDIRFUNC 0x0040
#define GLOB_BRACE 0x0080
#define GLOB_MAGCHAR 0x0100
#define GLOB_NOMAGIC 0x0200
#define GLOB_QUOTE 0x0400
#define GLOB_TILDE 0x0800
#define GLOB_LIMIT 0x1000

/* Why a search failed. */
#define GLOB_NOSPACE (-1)
#define GLOB_ABORTED (-2)
#define GLOB_NOMATCH (-3)

__BEGIN_DECLS

int glob(const char *_SYSROOT_RESTRICT, int, int (*)(const char *, int), glob_t *_SYSROOT_RESTRICT) _SYSROOT_INODE64(glob);
#ifdef __BLOCKS__
int glob_b(const char *_SYSROOT_RESTRICT, int, __attribute__((__noescape__)) int (^)(const char *, int),
           glob_t *_SYSROOT_RESTRICT) _SYSROOT_INODE64(glob_b);
#endif
void globfree(glob_t *);

__END_DECLS

#endif
