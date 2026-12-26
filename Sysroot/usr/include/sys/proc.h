/* A process as the kernel describes it to others. See sysctl(3), KERN_PROC. */
#ifndef _SYSROOT_SYS_PROC_H
#define _SYSROOT_SYS_PROC_H

#include <mach/boolean.h>
#include <sys/time.h>
#include <sys/types.h>

typedef u_int32_t fixpt_t;
typedef int32_t segsz_t;

struct proc;
struct vnode;
struct user;
struct pgrp;
struct sigacts;

/* Only the size of this is of use. */
struct vmspace {
    int32_t dummy;
    caddr_t dummy2;
    int32_t dummy3[5];
    caddr_t dummy4[3];
};

#define MAXCOMLEN 16

struct extern_proc {
    union {
        struct {
            struct proc *__p_forw;
            struct proc *__p_back;
        } p_st1;
        struct timeval __p_starttime;
    } p_un;
    struct vmspace *p_vmspace;
    struct sigacts *p_sigacts;
    int p_flag;
    char p_stat;
    pid_t p_pid;
    pid_t p_oppid;
    int p_dupfd;
    caddr_t user_stack;
    void *exit_thread;
    int p_debugger;
    boolean_t sigwait;
    u_int p_estcpu;
    int p_cpticks;
    fixpt_t p_pctcpu;
    void *p_wchan;
    char *p_wmesg;
    u_int p_swtime;
    u_int p_slptime;
    struct itimerval p_realtimer;
    struct timeval p_rtime;
    u_quad_t p_uticks;
    u_quad_t p_sticks;
    u_quad_t p_iticks;
    int p_traceflag;
    struct vnode *p_tracep;
    int p_siglist;
    struct vnode *p_textvp;
    int p_holdcnt;
    sigset_t p_sigmask;
    sigset_t p_sigignore;
    sigset_t p_sigcatch;
    u_char p_priority;
    u_char p_usrpri;
    char p_nice;
    char p_comm[MAXCOMLEN + 1];
    struct pgrp *p_pgrp;
    struct user *p_addr;
    u_short p_xstat;
    u_short p_acflag;
    struct rusage *p_ru;
};
#define p_forw p_un.p_st1.__p_forw
#define p_back p_un.p_st1.__p_back
#define p_starttime p_un.__p_starttime

/* p_stat: being made, ready to run, asleep, stopped, or ended and not yet
 * waited for. */
#define SIDL 1
#define SRUN 2
#define SSLEEP 3
#define SSTOP 4
#define SZOMB 5

/* p_flag. */
#define P_CONTROLT 0x00000002
#define P_LP64 0x00000004
#define P_PPWAIT 0x00000010
#define P_SUGID 0x00000100
#define P_TRACED 0x00000800
#define P_WEXIT 0x00002000
#define P_EXEC 0x00004000
#define P_TRANSLATED 0x00020000

#endif
