/* The flags of posix_spawnattr_setflags(3). */
#ifndef _SYSROOT_SYS_SPAWN_H
#define _SYSROOT_SYS_SPAWN_H

#define POSIX_SPAWN_RESETIDS 0x0001
#define POSIX_SPAWN_SETPGROUP 0x0002
#define POSIX_SPAWN_SETSIGDEF 0x0004
#define POSIX_SPAWN_SETSIGMASK 0x0008

/* The system's own: replace this process, stop the new one before it runs,
 * start a session, and close every descriptor not named. */
#define POSIX_SPAWN_SETEXEC 0x0040
#define POSIX_SPAWN_START_SUSPENDED 0x0080
#define POSIX_SPAWN_SETSID 0x0400
#define POSIX_SPAWN_CLOEXEC_DEFAULT 0x4000

#endif
