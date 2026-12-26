/* Random bytes from the kernel. See getentropy(2). */
#ifndef _SYSROOT_SYS_RANDOM_H
#define _SYSROOT_SYS_RANDOM_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;

__BEGIN_DECLS

int getentropy(void *, size_t);

__END_DECLS

#endif
