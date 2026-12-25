/* Function-like macros of <sys/wait.h>: reading a status from wait(2), and
 * making one. */
#ifndef _SYSROOT_MACROS_SYS_WAIT_H_
#define _SYSROOT_MACROS_SYS_WAIT_H_

/* The status as an int. w may be an int or a union wait, whose members all
 * share the same storage, and need not be a variable. */
#define _W_INT(w) \
    (__extension__ ({ \
        __typeof__(w) __sysroot_status = (w); \
        *(int *)(void *)&__sysroot_status; \
    }))

/* The low seven bits: 0 for an exit, _WSTOPPED for a stopped or continued
 * process, and otherwise the signal that ended it. */
#define _WSTATUS(x) (_W_INT(x) & 0177)

/* The second byte: the exit code, or the signal that stopped the process.
 * A continued process reports SIGCONT (19) there. */
#define WEXITSTATUS(x) ((_W_INT(x) >> 8) & 0xff)
#define WSTOPSIG(x) ((_W_INT(x) >> 8) & 0xff)

#define WIFEXITED(x) (_WSTATUS(x) == 0)
#define WIFSTOPPED(x) (_WSTATUS(x) == _WSTOPPED && WSTOPSIG(x) != 19)
#define WIFCONTINUED(x) (_WSTATUS(x) == _WSTOPPED && WSTOPSIG(x) == 19)
#define WIFSIGNALED(x) (_WSTATUS(x) != 0 && _WSTATUS(x) != _WSTOPPED)

/* For a process a signal ended: which one, and whether it left a core. */
#define WTERMSIG(x) _WSTATUS(x)
#define WCOREDUMP(x) (_W_INT(x) & WCOREFLAG)

/* The statuses of an exit with code ret (or an end by signal sig) and of a
 * stop by signal sig. */
#define W_EXITCODE(ret, sig) (((ret) << 8) | (sig))
#define W_STOPCODE(sig) (((sig) << 8) | _WSTOPPED)

#endif
