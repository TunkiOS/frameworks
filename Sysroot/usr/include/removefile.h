/* Removing files and directories. See removefile(3). */
#ifndef _SYSROOT_REMOVEFILE_H
#define _SYSROOT_REMOVEFILE_H

#include <stdint.h>
#include <sys/cdefs.h>

struct _removefile_state;
typedef struct _removefile_state *removefile_state_t;
typedef uint32_t removefile_flags_t;

/* How to remove. */
enum {
    REMOVEFILE_RECURSIVE = 1 << 0,
    REMOVEFILE_KEEP_PARENT = 1 << 1,
    REMOVEFILE_SECURE_7_PASS = 1 << 2,
    REMOVEFILE_SECURE_35_PASS = 1 << 3,
    REMOVEFILE_SECURE_1_PASS = 1 << 4,
    REMOVEFILE_SECURE_3_PASS = 1 << 5,
    REMOVEFILE_SECURE_1_PASS_ZERO = 1 << 6,
    REMOVEFILE_CROSS_MOUNT = 1 << 7,
    REMOVEFILE_ALLOW_LONG_PATHS = 1 << 8,
    REMOVEFILE_CLEAR_PURGEABLE = 1 << 9
};

/* What removefile_state_get() and removefile_state_set() are about. */
enum {
    REMOVEFILE_STATE_CONFIRM_CALLBACK = 1,
    REMOVEFILE_STATE_CONFIRM_CONTEXT = 2,
    REMOVEFILE_STATE_ERROR_CALLBACK = 3,
    REMOVEFILE_STATE_ERROR_CONTEXT = 4,
    REMOVEFILE_STATE_ERRNO = 5,
    REMOVEFILE_STATE_STATUS_CALLBACK = 6,
    REMOVEFILE_STATE_STATUS_CONTEXT = 7,
    REMOVEFILE_STATE_FTSENT = 8
};

/* What a callback answers. */
enum { REMOVEFILE_PROCEED = 0, REMOVEFILE_SKIP = 1, REMOVEFILE_STOP = 2 };
typedef int (*removefile_callback_t)(removefile_state_t, const char *, void *);

__BEGIN_DECLS

int removefile(const char *, removefile_state_t, removefile_flags_t);
int removefileat(int, const char *, removefile_state_t, removefile_flags_t);
int removefile_cancel(removefile_state_t);
removefile_state_t removefile_state_alloc(void);
int removefile_state_free(removefile_state_t);
int removefile_state_get(removefile_state_t, uint32_t, void *);
int removefile_state_set(removefile_state_t, uint32_t, const void *);

__END_DECLS

#endif
