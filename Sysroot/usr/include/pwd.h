/* The users of the system. POSIX <pwd.h>; see getpwnam(3). */
#ifndef _SYSROOT_PWD_H
#define _SYSROOT_PWD_H

#include <_darwin/types.h>

typedef __darwin_uid_t uid_t;
typedef __darwin_gid_t gid_t;
typedef __darwin_size_t size_t;

struct passwd {
    char *pw_name;
    char *pw_passwd;
    uid_t pw_uid;
    gid_t pw_gid;
    __darwin_time_t pw_change;
    char *pw_class;
    char *pw_gecos;
    char *pw_dir;
    char *pw_shell;
    __darwin_time_t pw_expire;
};

__BEGIN_DECLS

struct passwd *getpwnam(const char *);
struct passwd *getpwuid(uid_t);
int getpwnam_r(const char *, struct passwd *, char *, size_t, struct passwd **);
int getpwuid_r(uid_t, struct passwd *, char *, size_t, struct passwd **);

/* All users, one after another. */
struct passwd *getpwent(void);
void setpwent(void);
void endpwent(void);

__END_DECLS

#endif
