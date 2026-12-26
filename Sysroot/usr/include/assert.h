/* assert(): C11 7.2, assert(3). The standard has every inclusion define the
 * macro again according to NDEBUG, so only the function is guarded. */
#ifndef _SYSROOT_ASSERT_H
#define _SYSROOT_ASSERT_H

#include <sys/cdefs.h>

__BEGIN_DECLS
/* Reports the failed expression and aborts. */
void __assert_rtn(const char *function, const char *file, int line, const char *expression) __dead2 __cold;
__END_DECLS

#ifndef __cplusplus
#define static_assert _Static_assert
#endif

#endif

#undef assert
#ifdef NDEBUG
#define assert(expression) ((void)0)
#else
#define assert(expression) \
    ((expression) ? (void)0 : __assert_rtn(__func__, __FILE_NAME__, __LINE__, #expression))
#endif
