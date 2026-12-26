/* Exceptions, for mistakes in a program, and the assertions that raise
 * them. See NSException and "Assertions and Logging" in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_EXCEPTION_H
#define _SYSROOT_NS_EXCEPTION_H

#include <Foundation/NSObject.h>
#include <Foundation/NSString.h>
#include <setjmp.h>
#include <stdarg.h>

@class NSArray<ObjectType>, NSDictionary<KeyType, ObjectType>, NSNumber, NSString;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSExceptionName NS_EXTENSIBLE_STRING_ENUM;

FOUNDATION_EXPORT const NSExceptionName NSGenericException;
FOUNDATION_EXPORT const NSExceptionName NSRangeException;
FOUNDATION_EXPORT const NSExceptionName NSInvalidArgumentException;
FOUNDATION_EXPORT const NSExceptionName NSInternalInconsistencyException;
FOUNDATION_EXPORT const NSExceptionName NSMallocException;
FOUNDATION_EXPORT const NSExceptionName NSObjectInaccessibleException;
FOUNDATION_EXPORT const NSExceptionName NSObjectNotAvailableException;
FOUNDATION_EXPORT const NSExceptionName NSDestinationInvalidException;
FOUNDATION_EXPORT const NSExceptionName NSOldStyleException;

FOUNDATION_EXPORT
@interface NSException : NSObject <NSCopying, NSSecureCoding>

+ (NSException *)exceptionWithName:(NSExceptionName)name
                            reason:(nullable NSString *)reason
                          userInfo:(nullable NSDictionary *)userInfo;
- (instancetype)initWithName:(NSExceptionName)name
                      reason:(nullable NSString *)reason
                    userInfo:(nullable NSDictionary *)userInfo NS_DESIGNATED_INITIALIZER;

@property (readonly, copy) NSExceptionName name;
@property (nullable, readonly, copy) NSString *reason;
@property (nullable, readonly, copy) NSDictionary *userInfo;

/* Where it was raised. */
@property (readonly, copy) NSArray<NSNumber *> *callStackReturnAddresses;
@property (readonly, copy) NSArray<NSString *> *callStackSymbols;

- (void)raise;

@end

@interface NSException (NSExceptionRaisingConveniences)
+ (void)raise:(NSExceptionName)name format:(NSString *)format, ... NS_FORMAT_FUNCTION(2, 3);
+ (void)raise:(NSExceptionName)name format:(NSString *)format arguments:(va_list)arguments NS_FORMAT_FUNCTION(2, 0);
@end

/* Called with an exception nothing caught, before the program ends. */
typedef void NSUncaughtExceptionHandler(NSException *exception);
FOUNDATION_EXPORT NSUncaughtExceptionHandler *_Nullable NSGetUncaughtExceptionHandler(void);
FOUNDATION_EXPORT void NSSetUncaughtExceptionHandler(NSUncaughtExceptionHandler *_Nullable handler);

/* What a failed assertion is told to: the thread's, whose dictionary has it
 * under the key. */
FOUNDATION_EXPORT NSString *const NSAssertionHandlerKey;

FOUNDATION_EXPORT
@interface NSAssertionHandler : NSObject
@property (class, readonly, strong) NSAssertionHandler *currentHandler;
- (void)handleFailureInMethod:(SEL)selector
                       object:(id)object
                         file:(NSString *)file
                   lineNumber:(NSInteger)line
                  description:(nullable NSString *)format, ... NS_FORMAT_FUNCTION(5, 6);
- (void)handleFailureInFunction:(NSString *)function
                           file:(NSString *)file
                     lineNumber:(NSInteger)line
                    description:(nullable NSString *)format, ... NS_FORMAT_FUNCTION(4, 5);
@end

NS_ASSUME_NONNULL_END

/*
 * Assertions: NSAssert in methods, NSCAssert anywhere. A condition that
 * does not hold goes to the assertion handler with a format and what it
 * prints. With NS_BLOCK_ASSERTIONS defined nothing is evaluated.
 */
#ifdef NS_BLOCK_ASSERTIONS
#define NSAssert(condition, ...) ((void)0)
#define NSCAssert(condition, ...) ((void)0)
#else
#define NSAssert(condition, ...) \
    ((condition) ? (void)0 \
                 : [[NSAssertionHandler currentHandler] handleFailureInMethod:_cmd \
                                                                       object:self \
                                                                         file:@(__FILE_NAME__) \
                                                                   lineNumber:__LINE__ \
                                                                  description:__VA_ARGS__])
#define NSCAssert(condition, ...) \
    ((condition) ? (void)0 \
                 : [[NSAssertionHandler currentHandler] handleFailureInFunction:@(__PRETTY_FUNCTION__) \
                                                                           file:@(__FILE_NAME__) \
                                                                     lineNumber:__LINE__ \
                                                                    description:__VA_ARGS__])
#endif

/* From before macros took a variable number of arguments. The parentheses
 * keep a condition that is itself a macro, with commas in it, one argument. */
#define NSAssert1(condition, format, a) NSAssert((condition), format, a)
#define NSAssert2(condition, format, a, b) NSAssert((condition), format, a, b)
#define NSAssert3(condition, format, a, b, c) NSAssert((condition), format, a, b, c)
#define NSAssert4(condition, format, a, b, c, d) NSAssert((condition), format, a, b, c, d)
#define NSAssert5(condition, format, a, b, c, d, e) NSAssert((condition), format, a, b, c, d, e)
#define NSCAssert1(condition, format, a) NSCAssert((condition), format, a)
#define NSCAssert2(condition, format, a, b) NSCAssert((condition), format, a, b)
#define NSCAssert3(condition, format, a, b, c) NSCAssert((condition), format, a, b, c)
#define NSCAssert4(condition, format, a, b, c, d) NSCAssert((condition), format, a, b, c, d)
#define NSCAssert5(condition, format, a, b, c, d, e) NSCAssert((condition), format, a, b, c, d, e)

#define NSParameterAssert(condition) NSAssert((condition), @"Invalid parameter not satisfying: %@", @#condition)
#define NSCParameterAssert(condition) NSCAssert((condition), @"Invalid parameter not satisfying: %@", @#condition)

#endif
