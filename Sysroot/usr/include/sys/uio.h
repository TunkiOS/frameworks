/* Reading and writing from several buffers at once. POSIX <sys/uio.h>; see
 * readv(2) and writev(2). */
#ifndef _SYSROOT_SYS_UIO_H
#define _SYSROOT_SYS_UIO_H

#include <_darwin/iovec.h>

typedef __darwin_ssize_t ssize_t;
typedef __darwin_off_t off_t;

__BEGIN_DECLS

ssize_t readv(int, const struct iovec *, int);
ssize_t writev(int, const struct iovec *, int);
ssize_t preadv(int, const struct iovec *, int, off_t);
ssize_t pwritev(int, const struct iovec *, int, off_t);

__END_DECLS

#endif
