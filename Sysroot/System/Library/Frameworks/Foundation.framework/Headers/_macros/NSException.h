/* Function-like macros of <Foundation/NSException.h>. */
#ifndef _SYSROOT_MACROS_FOUNDATION_NSEXCEPTION_H_
#define _SYSROOT_MACROS_FOUNDATION_NSEXCEPTION_H_

/* Return v, of type t, from between NS_DURING and NS_HANDLER. */
#define NS_VALUERETURN(v, t) return (v)

/* When condition is false the thread's assertion handler gets the format
   desc and its arguments: with the method and its object, or, in the NSC
   forms, with the function. Nothing is checked, nor evaluated, where
   NS_BLOCK_ASSERTIONS is defined. */
#if defined(NS_BLOCK_ASSERTIONS)
#define NSAssert(condition, desc, ...) do { } while (0)
#define NSCAssert(condition, desc, ...) do { } while (0)
#else
#define NSAssert(condition, desc, ...) \
    do { \
        if (__builtin_expect(!(condition), 0)) { \
            NSString *__sysroot_file = @(__FILE__); \
            [[NSAssertionHandler currentHandler] handleFailureInMethod:_cmd object:self \
                file:__sysroot_file lineNumber:__LINE__ description:(desc), ##__VA_ARGS__]; \
        } \
    } while (0)
#define NSCAssert(condition, desc, ...) \
    do { \
        if (__builtin_expect(!(condition), 0)) { \
            NSString *__sysroot_file = @(__FILE__); \
            [[NSAssertionHandler currentHandler] handleFailureInFunction:@(__PRETTY_FUNCTION__) \
                file:__sysroot_file lineNumber:__LINE__ description:(desc), ##__VA_ARGS__]; \
        } \
    } while (0)
#endif

/* The forms with a given number of arguments, and those that name the
   condition. */
#define NSAssert1(condition, desc, arg1) NSAssert(condition, desc, arg1)
#define NSAssert2(condition, desc, arg1, arg2) NSAssert(condition, desc, arg1, arg2)
#define NSAssert3(condition, desc, arg1, arg2, arg3) NSAssert(condition, desc, arg1, arg2, arg3)
#define NSAssert4(condition, desc, arg1, arg2, arg3, arg4) NSAssert(condition, desc, arg1, arg2, arg3, arg4)
#define NSAssert5(condition, desc, arg1, arg2, arg3, arg4, arg5) NSAssert(condition, desc, arg1, arg2, arg3, arg4, arg5)
#define NSParameterAssert(condition) NSAssert(condition, @"Invalid parameter not satisfying: %@", @#condition)
#define NSCAssert1(condition, desc, arg1) NSCAssert(condition, desc, arg1)
#define NSCAssert2(condition, desc, arg1, arg2) NSCAssert(condition, desc, arg1, arg2)
#define NSCAssert3(condition, desc, arg1, arg2, arg3) NSCAssert(condition, desc, arg1, arg2, arg3)
#define NSCAssert4(condition, desc, arg1, arg2, arg3, arg4) NSCAssert(condition, desc, arg1, arg2, arg3, arg4)
#define NSCAssert5(condition, desc, arg1, arg2, arg3, arg4, arg5) NSCAssert(condition, desc, arg1, arg2, arg3, arg4, arg5)
#define NSCParameterAssert(condition) NSCAssert(condition, @"Invalid parameter not satisfying: %@", @#condition)

#endif
