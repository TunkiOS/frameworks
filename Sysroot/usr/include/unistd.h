/* The system's basic services: descriptors, files, processes, users and
 * what the system can do. POSIX <unistd.h>; each function has a page in
 * section 2 or 3 of the manual. */
#ifndef _SYSROOT_UNISTD_H
#define _SYSROOT_UNISTD_H

#include <_darwin/types.h>
#include <stdint.h>
#include <sys/select.h>
#include <sys/unistd.h>

typedef __darwin_gid_t gid_t;
typedef __darwin_uid_t uid_t;
typedef __darwin_pid_t pid_t;
typedef __darwin_off_t off_t;
typedef __darwin_mode_t mode_t;
typedef __darwin_dev_t dev_t;
typedef __darwin_intptr_t intptr_t;
typedef __darwin_size_t size_t;
typedef __darwin_ssize_t ssize_t;
typedef __darwin_useconds_t useconds_t;
typedef __darwin_uuid_t uuid_t;

#ifndef NULL
#define __need_NULL
#include <stddef.h>
#endif

/* Which of POSIX's options the system has: the standard's date for one it
 * has, -1 for one it hasn't. */
#define _POSIX_THREADS 200112L
#define _POSIX_THREAD_ATTR_STACKADDR 200112L
#define _POSIX_THREAD_ATTR_STACKSIZE 200112L
#define _POSIX_THREAD_PROCESS_SHARED 200112L
#define _POSIX_THREAD_SAFE_FUNCTIONS 200112L
#define _POSIX_READER_WRITER_LOCKS 200112L
#define _POSIX_MAPPED_FILES 200112L
#define _POSIX_SPAWN 200112L
#define _POSIX_BARRIERS (-1)
#define _POSIX_CLOCK_SELECTION (-1)
#define _POSIX_MONOTONIC_CLOCK (-1)
#define _POSIX_SEMAPHORES (-1)
#define _POSIX_SHARED_MEMORY_OBJECTS (-1)
#define _POSIX_SPIN_LOCKS (-1)
#define _POSIX_THREAD_CPUTIME (-1)
#define _POSIX_THREAD_PRIORITY_SCHEDULING (-1)
#define _POSIX_THREAD_PRIO_INHERIT (-1)
#define _POSIX_THREAD_PRIO_PROTECT (-1)
#define _POSIX_THREAD_SPORADIC_SERVER (-1)
#define _POSIX_TIMEOUTS (-1)
#define _POSIX_TIMERS (-1)

#define STDIN_FILENO 0
#define STDOUT_FILENO 1
#define STDERR_FILENO 2

/* What lockf() does. */
#define F_ULOCK 0
#define F_LOCK 1
#define F_TLOCK 2
#define F_TEST 3

/* Limits and options for sysconf(3): sizes and counts... */
#define _SC_ARG_MAX 1
#define _SC_CHILD_MAX 2
#define _SC_CLK_TCK 3
#define _SC_NGROUPS_MAX 4
#define _SC_OPEN_MAX 5
#define _SC_LINE_MAX 15
#define _SC_RE_DUP_MAX 16
#define _SC_STREAM_MAX 26
#define _SC_TZNAME_MAX 27
#define _SC_PAGESIZE 29
#define _SC_PAGE_SIZE _SC_PAGESIZE
#define _SC_NPROCESSORS_CONF 57
#define _SC_NPROCESSORS_ONLN 58
#define _SC_GETGR_R_SIZE_MAX 70
#define _SC_GETPW_R_SIZE_MAX 71
#define _SC_HOST_NAME_MAX 72
#define _SC_LOGIN_NAME_MAX 73
#define _SC_THREAD_DESTRUCTOR_ITERATIONS 85
#define _SC_THREAD_KEYS_MAX 86
#define _SC_THREAD_STACK_MIN 93
#define _SC_THREAD_THREADS_MAX 94
#define _SC_TTY_NAME_MAX 101
#define _SC_ATEXIT_MAX 107
#define _SC_IOV_MAX 56
#define _SC_SYMLOOP_MAX 120
#define _SC_PHYS_PAGES 200

/* ...and the parts of the standards that are here. */
#define _SC_JOB_CONTROL 6
#define _SC_SAVED_IDS 7
#define _SC_VERSION 8
#define _SC_2_VERSION 17
#define _SC_ASYNCHRONOUS_IO 28
#define _SC_FSYNC 38
#define _SC_MAPPED_FILES 47
#define _SC_MEMLOCK 30
#define _SC_MEMORY_PROTECTION 32
#define _SC_MONOTONIC_CLOCK 74
#define _SC_SEMAPHORES 37
#define _SC_SHARED_MEMORY_OBJECTS 39
#define _SC_SPAWN 79
#define _SC_THREADS 96
#define _SC_THREAD_SAFE_FUNCTIONS 91
#define _SC_XOPEN_VERSION 116

/* For pathconf(2). */
#define _PC_LINK_MAX 1
#define _PC_MAX_CANON 2
#define _PC_MAX_INPUT 3
#define _PC_NAME_MAX 4
#define _PC_PATH_MAX 5
#define _PC_PIPE_BUF 6
#define _PC_CHOWN_RESTRICTED 7
#define _PC_NO_TRUNC 8
#define _PC_VDISABLE 9
#define _PC_CASE_SENSITIVE 11
#define _PC_CASE_PRESERVING 12
#define _PC_ALLOC_SIZE_MIN 16
#define _PC_FILESIZEBITS 18
#define _PC_SYMLINK_MAX 24
#define _PC_XATTR_SIZE_BITS 26
#define _PC_MIN_HOLE_SIZE 27

/* For confstr(3). */
#define _CS_PATH 1
#define _CS_DARWIN_USER_DIR 65536
#define _CS_DARWIN_USER_TEMP_DIR 65537
#define _CS_DARWIN_USER_CACHE_DIR 65538

__BEGIN_DECLS

/* Descriptors. */
int close(int);
int dup(int);
int dup2(int, int);
int pipe(int[2]);
ssize_t read(int, void *, size_t);
ssize_t write(int, const void *, size_t);
ssize_t pread(int, void *, size_t, off_t);
ssize_t pwrite(int, const void *, size_t, off_t);
off_t lseek(int, off_t, int);
int fsync(int);
void sync(void);
int ftruncate(int, off_t);
int lockf(int, int, off_t);
int isatty(int);
char *ttyname(int);
int ttyname_r(int, char *, size_t);
char *ctermid(char *);
pid_t tcgetpgrp(int);
int tcsetpgrp(int, pid_t);

/* Files by name. */
int access(const char *, int);
int faccessat(int, const char *, int, int);
int chown(const char *, uid_t, gid_t);
int fchown(int, uid_t, gid_t);
int lchown(const char *, uid_t, gid_t);
int fchownat(int, const char *, uid_t, gid_t, int);
int link(const char *, const char *);
int linkat(int, const char *, int, const char *, int);
int symlink(const char *, const char *);
int symlinkat(const char *, int, const char *);
ssize_t readlink(const char *_SYSROOT_RESTRICT, char *_SYSROOT_RESTRICT, size_t);
ssize_t readlinkat(int, const char *, char *, size_t);
int unlink(const char *);
int unlinkat(int, const char *, int);
int rmdir(const char *);
int truncate(const char *, off_t);
int undelete(const char *);
int revoke(const char *);

/* The working directory and the root. */
char *getcwd(char *, size_t);
char *getwd(char *);
int chdir(const char *);
int fchdir(int);
int chroot(const char *);

/* Processes. */
pid_t fork(void);
pid_t vfork(void);
int execv(const char *, char *const *);
int execve(const char *, char *const *, char *const *);
int execvp(const char *, char *const *);
int execvP(const char *, const char *, char *const *);
int execl(const char *, const char *, ...) __attribute__((__sentinel__));
int execle(const char *, const char *, ...);
int execlp(const char *, const char *, ...) __attribute__((__sentinel__));
void _exit(int) __dead2;
pid_t getpid(void);
pid_t getppid(void);
pid_t getpgid(pid_t);
pid_t getpgrp(void);
int setpgid(pid_t, pid_t);
pid_t setpgrp(void);
pid_t getsid(pid_t);
pid_t setsid(void);
int nice(int);

/* Time and memory. */
unsigned int alarm(unsigned int);
unsigned int sleep(unsigned int);
int usleep(useconds_t);
useconds_t ualarm(useconds_t, useconds_t);
int pause(void);
void *brk(const void *);
void *sbrk(int);
int getpagesize(void) __pure2;
int getdtablesize(void);

/* Users and groups. */
uid_t getuid(void);
uid_t geteuid(void);
gid_t getgid(void);
gid_t getegid(void);
int setuid(uid_t);
int seteuid(uid_t);
int setreuid(uid_t, uid_t);
int setgid(gid_t);
int setegid(gid_t);
int setregid(gid_t, gid_t);
int getgroups(int, gid_t[]);
int getgrouplist(const char *, int, int *, int *);
int initgroups(const char *, int);
int setgroups(int, const gid_t *);
int issetugid(void);
int getpeereid(int, uid_t *, gid_t *);
int pthread_getugid_np(uid_t *, gid_t *);
int pthread_setugid_np(uid_t, gid_t);
char *getlogin(void);
int getlogin_r(char *, size_t);
int setlogin(const char *);

/* The system. */
long sysconf(int);
long pathconf(const char *, int);
long fpathconf(int, int);
size_t confstr(int, char *, size_t);
int gethostname(char *, size_t);
int sethostname(const char *, int);
int getdomainname(char *, int);
int gethostuuid(uuid_t, const struct timespec *);
int syscall(int, ...);
int acct(const char *);

/* Names for temporary files. */
char *mkdtemp(char *);
int mkstemp(char *);
int mkstemps(char *, int);
int mkostemp(char *, int);
int mkostemps(char *, int, int);
char *mktemp(char *);
int mkstemp_dprotected_np(char *, int, int);
int mkpath_np(const char *, mode_t);
int mkpathat_np(int, const char *, mode_t);

/* Attributes of files, by getattrlist(2). */
int getattrlist(const char *, void *, void *, size_t, unsigned int);
int setattrlist(const char *, void *, void *, size_t, unsigned int);
int fgetattrlist(int, void *, void *, size_t, unsigned int);
int fsetattrlist(int, void *, void *, size_t, unsigned int);
int getattrlistat(int, const char *, void *, void *, size_t, unsigned long);
int getattrlistbulk(int, void *, void *, size_t, uint64_t);
int exchangedata(const char *, const char *, unsigned int);

/* Arguments, by getopt(3), and text. */
extern char *optarg;
extern int optind;
extern int opterr;
extern int optopt;
extern int optreset;
int getopt(int, char *const[], const char *);
char *crypt(const char *, const char *);
void encrypt(char *, int);
char *getpass(const char *);
void swab(const void *_SYSROOT_RESTRICT, void *_SYSROOT_RESTRICT, ssize_t);

__END_DECLS

#endif
