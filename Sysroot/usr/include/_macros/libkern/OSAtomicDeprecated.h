/* Deprecation notes of the OSAtomic functions, for <libkern/OSAtomicDeprecated.h>. */
#ifndef _SYSROOT_MACROS_LIBKERN_OSATOMICDEPRECATED_H_
#define _SYSROOT_MACROS_LIBKERN_OSATOMICDEPRECATED_H_

/* Deprecated since macOS 10.12, naming what to use instead. */
#define OSATOMIC_DEPRECATED_MSG(_r) "Use " #_r "() from <stdatomic.h>."
#define OSATOMIC_BARRIER_DEPRECATED_MSG(_r) "Use " #_r "() from <stdatomic.h>, whose default order is a full barrier."
#define OSATOMIC_DEPRECATED_REPLACE_WITH(_r) \
    __OS_AVAILABILITY_MSG(macosx, deprecated=10.12, OSATOMIC_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(ios, deprecated=10.0, OSATOMIC_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(tvos, deprecated=10.0, OSATOMIC_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(watchos, deprecated=3.0, OSATOMIC_DEPRECATED_MSG(_r))
#define OSATOMIC_BARRIER_DEPRECATED_REPLACE_WITH(_r) \
    __OS_AVAILABILITY_MSG(macosx, deprecated=10.12, OSATOMIC_BARRIER_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(ios, deprecated=10.0, OSATOMIC_BARRIER_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(tvos, deprecated=10.0, OSATOMIC_BARRIER_DEPRECATED_MSG(_r)) \
    __OS_AVAILABILITY_MSG(watchos, deprecated=3.0, OSATOMIC_BARRIER_DEPRECATED_MSG(_r))

#endif
