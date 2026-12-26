/* What compiled code and programs call to keep a block after the function
 * that made it returns. See "Block Implementation Specification" in clang's
 * documentation. */
#ifndef _SYSROOT_BLOCK_H
#define _SYSROOT_BLOCK_H

#include <os/base.h>

__BEGIN_DECLS

/* Copies a block to the heap, or counts another reference to one there; and
 * gives a reference back. */
extern void *_Block_copy(const void *block);
extern void _Block_release(const void *block);

__END_DECLS

/* The classes of blocks that capture nothing and of blocks on the stack. */
OS_EXPORT void *_NSConcreteGlobalBlock[32];
OS_EXPORT void *_NSConcreteStackBlock[32];

/* The same for a block of any type, giving back that type. A block written
 * out in the call may have commas, which make it several arguments. */
#define Block_copy(...) ((__typeof__(__VA_ARGS__))_Block_copy((const void *)(__VA_ARGS__)))
#define Block_release(...) _Block_release((const void *)(__VA_ARGS__))

#endif
