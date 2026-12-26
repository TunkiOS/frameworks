/* The types a method takes and returns. See NSMethodSignature in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_METHODSIGNATURE_H
#define _SYSROOT_NS_METHODSIGNATURE_H

#include <Foundation/NSObject.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_UNAVAILABLE("Swift has no NSInvocation")
@interface NSMethodSignature : NSObject

/* From a method's @encode string. The object and the selector are its
 * arguments 0 and 1. */
+ (nullable NSMethodSignature *)signatureWithObjCTypes:(const char *)types;

@property (readonly) NSUInteger numberOfArguments;
- (const char *)getArgumentTypeAtIndex:(NSUInteger)index NS_RETURNS_INNER_POINTER;
@property (readonly) NSUInteger frameLength;
- (BOOL)isOneway;
@property (readonly) const char *methodReturnType NS_RETURNS_INNER_POINTER;
@property (readonly) NSUInteger methodReturnLength;

@end

NS_ASSUME_NONNULL_END

#endif
