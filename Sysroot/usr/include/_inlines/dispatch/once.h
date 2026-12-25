/* Inline functions of <dispatch/once.h>: the names its dispatch_once macros
   stand for. */
#ifndef _SYSROOT_INLINES_DISPATCH_ONCE_H_
#define _SYSROOT_INLINES_DISPATCH_ONCE_H_

/* The header has made dispatch_once and dispatch_once_f macros for these
   functions, so the macros are put aside while the bodies call the library. */
#pragma push_macro("dispatch_once")
#pragma push_macro("dispatch_once_f")
#undef dispatch_once
#undef dispatch_once_f

DISPATCH_ASSUME_NONNULL_BEGIN

/* Run a block the first time a predicate comes here, and never again. */
DISPATCH_INLINE DISPATCH_ALWAYS_INLINE DISPATCH_NONNULL_ALL DISPATCH_NOTHROW DISPATCH_NO_UBSAN DISPATCH_SWIFT3_UNAVAILABLE("")
void _dispatch_once(dispatch_once_t *predicate, DISPATCH_NOESCAPE dispatch_block_t block)
{
    dispatch_once(predicate, block);
}

/* The same for a function and its argument. */
DISPATCH_INLINE DISPATCH_ALWAYS_INLINE DISPATCH_NONNULL1 DISPATCH_NONNULL3 DISPATCH_NOTHROW DISPATCH_NO_UBSAN DISPATCH_SWIFT3_UNAVAILABLE("")
void _dispatch_once_f(dispatch_once_t *predicate, void * _Nullable context, dispatch_function_t function)
{
    dispatch_once_f(predicate, context, function);
}

DISPATCH_ASSUME_NONNULL_END

#pragma pop_macro("dispatch_once_f")
#pragma pop_macro("dispatch_once")

#endif
