/* A message as an object. See NSInvocation in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_INVOCATION_H
#define _SYSROOT_NS_INVOCATION_H

#include <Foundation/NSObject.h>

@class NSMethodSignature;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_UNAVAILABLE("Swift has no NSInvocation")
@interface NSInvocation : NSObject

+ (NSInvocation *)invocationWithMethodSignature:(NSMethodSignature *)signature;
@property (readonly, retain) NSMethodSignature *methodSignature;

@property (nullable, assign) id target;
@property SEL selector;
- (void)getArgument:(void *)argument atIndex:(NSInteger)index;
- (void)setArgument:(void *)argument atIndex:(NSInteger)index;
- (void)getReturnValue:(void *)value;
- (void)setReturnValue:(void *)value;
- (void)retainArguments;
@property (readonly) BOOL argumentsRetained;

- (void)invoke;
- (void)invokeWithTarget:(id)target;

@end

NS_ASSUME_NONNULL_END

#endif
