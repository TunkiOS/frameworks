/* The groups of users. POSIX <grp.h>; see getgrnam(3). */
#ifndef _SYSROOT_GRP_H
#define _SYSROOT_GRP_H

#include <_darwin/types.h>

typedef __darwin_gid_t gid_t;
typedef __darwin_size_t size_t;

struct group {
    char *gr_name;
    char *gr_passwd;
    gid_t gr_gid;
    char **gr_mem;
};

__BEGIN_DECLS

struct group *getgrnam(const char *);
struct group *getgrgid(gid_t);
int getgrnam_r(const char *, struct group *, char *, size_t, struct group **);
int getgrgid_r(gid_t, struct group *, char *, size_t, struct group **);

/* All groups, one after another. */
struct group *getgrent(void);
void setgrent(void);
void endgrent(void);

__END_DECLS

#endif
