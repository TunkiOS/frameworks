/* The functions a thread is in. See backtrace(3). */
#ifndef _SYSROOT_EXECINFO_H
#define _SYSROOT_EXECINFO_H

#include <_darwin/types.h>
#include <stdint.h>

typedef __darwin_size_t size_t;
typedef __darwin_uuid_t uuid_t;

__BEGIN_DECLS

int backtrace(void **, int);
int backtrace_from_fp(void *, void **, int);
char **backtrace_symbols(void *const *, int);
void backtrace_symbols_fd(void *const *, int, int);

/* The library a function is in, by its UUID, and how far into it. */
struct image_offset {
    uuid_t uuid;
    uint32_t offset;
};
void backtrace_image_offsets(void *const *, struct image_offset *, int);

__END_DECLS

#endif
