/* Function-like macros of <dispatch/data.h>: how the library's own
   destructors for data buffers are declared. */
#ifndef _SYSROOT_MACROS_DISPATCH_DATA_H_
#define _SYSROOT_MACROS_DISPATCH_DATA_H_

/* An exported block constant naming one way to free a buffer. */
#define DISPATCH_DATA_DESTRUCTOR_TYPE_DECL(name) \
    DISPATCH_EXPORT const dispatch_block_t _dispatch_data_destructor_##name

#endif
