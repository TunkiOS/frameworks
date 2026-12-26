/* Memory in the caller's stack frame, gone when it returns: alloca(3). */
#ifndef _SYSROOT_ALLOCA_H
#define _SYSROOT_ALLOCA_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;

__BEGIN_DECLS
void *alloca(size_t size);
__END_DECLS

/* No function can do this for its caller: it is always the compiler's. */
#define alloca(size) __builtin_alloca(size)

#endif
