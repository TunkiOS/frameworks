/* Semaphores with names. POSIX <semaphore.h>; see sem_open(2). */
#ifndef _SYSROOT_SYS_SEMAPHORE_H
#define _SYSROOT_SYS_SEMAPHORE_H

#include <sys/cdefs.h>

typedef int sem_t;

#define SEM_VALUE_MAX 32767
#define SEM_FAILED ((sem_t *)-1)

__BEGIN_DECLS

sem_t *sem_open(const char *, int, ...);
int sem_close(sem_t *);
int sem_unlink(const char *);
int sem_wait(sem_t *);
int sem_trywait(sem_t *);
int sem_post(sem_t *);

/* The system has no semaphores without names: these only fail. */
int sem_init(sem_t *, int, unsigned int) __deprecated;
int sem_destroy(sem_t *) __deprecated;
int sem_getvalue(sem_t *_SYSROOT_RESTRICT, int *_SYSROOT_RESTRICT) __deprecated;

__END_DECLS

#endif
