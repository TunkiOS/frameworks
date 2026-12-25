/* Copying and releasing blocks, for <Block.h>. */
#ifndef _SYSROOT_MACROS_BLOCK_H_
#define _SYSROOT_MACROS_BLOCK_H_

/* A copy of a block keeps the block's type; both call the runtime. */
#define Block_copy(...) ((__typeof__(__VA_ARGS__))_Block_copy((const void *)(__VA_ARGS__)))
#define Block_release(...) _Block_release((const void *)(__VA_ARGS__))

#endif
