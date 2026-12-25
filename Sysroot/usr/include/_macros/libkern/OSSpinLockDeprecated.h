/* Deprecation notes of the spin locks, for <libkern/OSSpinLockDeprecated.h>. */
#ifndef _SYSROOT_MACROS_LIBKERN_OSSPINLOCKDEPRECATED_H_
#define _SYSROOT_MACROS_LIBKERN_OSSPINLOCKDEPRECATED_H_

/* Deprecated since macOS 10.12, naming what to use instead. */
#define OSSPINLOCK_DEPRECATED_MSG(_r) "Use " #_r "() from <os/lock.h>."
#define OSSPINLOCK_DEPRECATED_REPLACE_WITH(_r) \
    __OS_AVAILABILITY_MSG(macosx, deprecated=10.12, OSSPINLOCK_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(ios, deprecated=10.0, OSSPINLOCK_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(tvos, deprecated=10.0, OSSPINLOCK_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(watchos, deprecated=3.0, OSSPINLOCK_DEPRECATED_MSG(_r))

#endif
