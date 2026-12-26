/* Waiting for child processes. POSIX <sys/wait.h>; see wait(2). */
#ifndef _SYSROOT_SYS_WAIT_H
#define _SYSROOT_SYS_WAIT_H

#include <sys/signal.h>
#include <sys/resource.h>

typedef __darwin_id_t id_t;
typedef __darwin_pid_t pid_t;

/* Which children waitid() is about. */
typedef enum { P_ALL, P_PID, P_PGID } idtype_t;

#define WAIT_ANY (-1)
#define WAIT_MYPGRP 0

/* Options. */
#define WNOHANG 0x1
#define WUNTRACED 0x2
#define WEXITED 0x4
#define WSTOPPED 0x8
#define WCONTINUED 0x10
#define WNOWAIT 0x20

/*
 * A status is sixteen bits. The low seven say how the child ended: 0 is an
 * exit, 0x7f a stop, anything else the signal that ended it. The eighth is
 * set if there was a core dump. The high byte is the exit status or the
 * signal that stopped the child; a child that was continued has SIGCONT
 * there under a stop.
 */
#define WCOREFLAG 0x80
#define WTERMSIG(status) ((status) & 0x7f)
#define WSTOPSIG(status) ((int)(status) >> 8)
#define WEXITSTATUS(status) (((status) >> 8) & 0xff)
#define WCOREDUMP(status) ((status) & WCOREFLAG)
#define WIFEXITED(status) (WTERMSIG(status) == 0)
#define WIFSIGNALED(status) (WTERMSIG(status) != 0 && WTERMSIG(status) != 0x7f)
#define WIFSTOPPED(status) (WTERMSIG(status) == 0x7f && WSTOPSIG(status) != SIGCONT)
#define WIFCONTINUED(status) (WTERMSIG(status) == 0x7f && WSTOPSIG(status) == SIGCONT)

__BEGIN_DECLS

pid_t wait(int *);
pid_t waitpid(pid_t, int *, int);
int waitid(idtype_t, id_t, siginfo_t *, int);
pid_t wait3(int *, int, struct rusage *);
pid_t wait4(pid_t, int *, int, struct rusage *);

__END_DECLS

#endif
