/*
 * <removefile.h> for a sysroot without it (Scripts/darwin-sysroot.sh
 * installs it there). It declares what swift-foundation's FileManager calls
 * to remove a file or a directory tree, with the names, types and values of
 * the macOS SDK's declarations; libSystem exports the functions on macOS
 * (from libremovefile), and Scripts/sysroot/exports adds them to the
 * sysroot's stubs.
 */
#ifndef _REMOVEFILE_SYSROOT_H
#define _REMOVEFILE_SYSROOT_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Flags for removefile. */
typedef uint32_t removefile_flags_t;
enum {
    REMOVEFILE_RECURSIVE = 1 << 0, /* a directory with what it holds */
};

/* What one removal keeps between calls: its callbacks and the last error. */
typedef struct _removefile_state *removefile_state_t;

removefile_state_t removefile_state_alloc(void);
int removefile_state_free(removefile_state_t state);
int removefile_state_get(removefile_state_t state, uint32_t key, void *dst);
int removefile_state_set(removefile_state_t state, uint32_t key, const void *value);

/* The keys of removefile_state_get and removefile_state_set. */
enum {
    REMOVEFILE_STATE_CONFIRM_CALLBACK = 1, /* asked before each item */
    REMOVEFILE_STATE_CONFIRM_CONTEXT = 2,
    REMOVEFILE_STATE_ERROR_CALLBACK = 3, /* told of each failure */
    REMOVEFILE_STATE_ERROR_CONTEXT = 4,
    REMOVEFILE_STATE_ERRNO = 5, /* the last error, an int */
};

/* A callback's answer: go on, leave this item, or stop. */
typedef int (*removefile_callback_t)(removefile_state_t state, const char *path, void *context);
enum {
    REMOVEFILE_PROCEED = 0,
    REMOVEFILE_SKIP = 1,
    REMOVEFILE_STOP = 2,
};

/* Removes path; 0, or -1 with errno set. */
int removefile(const char *path, removefile_state_t state, removefile_flags_t flags);

#ifdef __cplusplus
}
#endif

#endif
