/* An alternate signal stack, for <signal.h> and <sys/ucontext.h>. See
 * sigaltstack(2). */
#ifndef _SYSROOT_SIGSTACK_H
#define _SYSROOT_SIGSTACK_H

#include <_darwin/types.h>

struct __darwin_sigaltstack {
    void *ss_sp;
    __darwin_size_t ss_size;
    int ss_flags;
};
typedef struct __darwin_sigaltstack stack_t;

#endif
