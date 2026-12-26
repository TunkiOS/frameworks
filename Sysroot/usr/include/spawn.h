/* Starting a program in a new process. POSIX <spawn.h>; see
 * posix_spawn(2). */
#ifndef _SYSROOT_SPAWN_H
#define _SYSROOT_SPAWN_H

#include <sched.h>
#include <sys/spawn.h>
#include <sys/types.h>

typedef __darwin_sigset_t sigset_t;

typedef void *posix_spawnattr_t;
typedef void *posix_spawn_file_actions_t;

__BEGIN_DECLS

int posix_spawn(pid_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT, const posix_spawn_file_actions_t *,
                const posix_spawnattr_t *_SYSROOT_RESTRICT, char *const[_SYSROOT_RESTRICT], char *const[_SYSROOT_RESTRICT]);
int posix_spawnp(pid_t *_SYSROOT_RESTRICT, const char *_SYSROOT_RESTRICT, const posix_spawn_file_actions_t *,
                 const posix_spawnattr_t *_SYSROOT_RESTRICT, char *const[_SYSROOT_RESTRICT], char *const[_SYSROOT_RESTRICT]);

/* What to do with descriptors and the working directory first. */
int posix_spawn_file_actions_init(posix_spawn_file_actions_t *);
int posix_spawn_file_actions_destroy(posix_spawn_file_actions_t *);
int posix_spawn_file_actions_addopen(posix_spawn_file_actions_t *_SYSROOT_RESTRICT, int, const char *_SYSROOT_RESTRICT, int, mode_t);
int posix_spawn_file_actions_addclose(posix_spawn_file_actions_t *, int);
int posix_spawn_file_actions_adddup2(posix_spawn_file_actions_t *, int, int);
int posix_spawn_file_actions_addinherit_np(posix_spawn_file_actions_t *, int);
int posix_spawn_file_actions_addchdir_np(posix_spawn_file_actions_t *, const char *_SYSROOT_RESTRICT);
int posix_spawn_file_actions_addfchdir_np(posix_spawn_file_actions_t *, int);

/* What the process is like. */
int posix_spawnattr_init(posix_spawnattr_t *);
int posix_spawnattr_destroy(posix_spawnattr_t *);
int posix_spawnattr_getflags(const posix_spawnattr_t *_SYSROOT_RESTRICT, short *_SYSROOT_RESTRICT);
int posix_spawnattr_setflags(posix_spawnattr_t *, short);
int posix_spawnattr_getpgroup(const posix_spawnattr_t *_SYSROOT_RESTRICT, pid_t *_SYSROOT_RESTRICT);
int posix_spawnattr_setpgroup(posix_spawnattr_t *, pid_t);
int posix_spawnattr_getsigdefault(const posix_spawnattr_t *_SYSROOT_RESTRICT, sigset_t *_SYSROOT_RESTRICT);
int posix_spawnattr_setsigdefault(posix_spawnattr_t *_SYSROOT_RESTRICT, const sigset_t *_SYSROOT_RESTRICT);
int posix_spawnattr_getsigmask(const posix_spawnattr_t *_SYSROOT_RESTRICT, sigset_t *_SYSROOT_RESTRICT);
int posix_spawnattr_setsigmask(posix_spawnattr_t *_SYSROOT_RESTRICT, const sigset_t *_SYSROOT_RESTRICT);

__END_DECLS

#endif
