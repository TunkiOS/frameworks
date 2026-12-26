/* struct iovec and its size_t, for <sys/uio.h> and <sys/socket.h>. See readv(2). */
#ifndef _SYSROOT_IOVEC_H
#define _SYSROOT_IOVEC_H

#include <_darwin/types.h>

typedef __darwin_size_t size_t;

struct iovec {
    void *iov_base;
    size_t iov_len;
};

#endif
