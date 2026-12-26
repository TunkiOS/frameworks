/* Signals. C and POSIX <signal.h>; see signal(3), sigaction(2),
 * sigprocmask(2) and kill(2). The numbers and types are in <sys/signal.h>. */
#ifndef _SYSROOT_SIGNAL_H
#define _SYSROOT_SIGNAL_H

#include <_darwin/pthread.h>
#include <_darwin/timespec.h>
#include <sys/signal.h>

typedef __darwin_pid_t pid_t;
typedef __darwin_uid_t uid_t;

/* bsd_signal() and sigset() say that a handler may be null, SIG_DFL. No
 * other pointer here says whether it may, and clang need not ask. */
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnullability-completeness"

__BEGIN_DECLS

/* The names and descriptions of the signals, by number. */
extern const char *const sys_signame[NSIG];
extern const char *const sys_siglist[NSIG];

/* Sending. */
int raise(int);
int kill(pid_t, int);
int killpg(pid_t, int);
int pthread_kill(pthread_t, int);

/* What happens when one arrives. */
int sigaction(int, const struct sigaction *_SYSROOT_RESTRICT, struct sigaction *_SYSROOT_RESTRICT);
int sigaltstack(const stack_t *_SYSROOT_RESTRICT, stack_t *_SYSROOT_RESTRICT);
int siginterrupt(int, int);
void (*_Nullable bsd_signal(int, void (*_Nullable)(int)))(int);
void (*_Nullable sigset(int, void (*_Nullable)(int)))(int);
int sigignore(int);
int sighold(int);
int sigrelse(int);
int sigpause(int);

/* Blocking and waiting. */
int sigprocmask(int, const sigset_t *_SYSROOT_RESTRICT, sigset_t *_SYSROOT_RESTRICT);
int pthread_sigmask(int, const sigset_t *, sigset_t *);
int sigpending(sigset_t *);
int sigsuspend(const sigset_t *);
int sigwait(const sigset_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT);

/* Sets of signals. */
int sigemptyset(sigset_t *);
int sigfillset(sigset_t *);
int sigaddset(sigset_t *, int);
int sigdelset(sigset_t *, int);
int sigismember(const sigset_t *, int);

void psignal(int, const char *);

__END_DECLS

#pragma clang diagnostic pop

/* The set with only this signal in it. */
#define sigmask(number) (1 << ((number) - 1))

#endif
