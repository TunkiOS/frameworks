/* The lock of an @synchronized statement: one for each object, which a
 * thread may take again while it has it. */
#ifndef _SYSROOT_OBJC_SYNC_H
#define _SYSROOT_OBJC_SYNC_H

#include <objc/objc.h>

/* Both return one of these. Leaving a lock that is not the thread's own is
 * an error. */
enum {
    OBJC_SYNC_SUCCESS = 0,
    OBJC_SYNC_NOT_OWNING_THREAD_ERROR = -1
};

OBJC_EXPORT int objc_sync_enter(id _Nonnull object);
OBJC_EXPORT int objc_sync_exit(id _Nonnull object);

#endif
