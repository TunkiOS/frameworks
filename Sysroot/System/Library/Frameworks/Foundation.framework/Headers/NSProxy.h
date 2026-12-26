/* A root class for objects that stand for others and pass on what they are
 * sent. See NSProxy in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_PROXY_H
#define _SYSROOT_NS_PROXY_H

#include <Foundation/NSObject.h>

@class NSInvocation, NSMethodSignature;

NS_ASSUME_NONNULL_BEGIN

NS_ROOT_CLASS
FOUNDATION_EXPORT
@interface NSProxy <NSObject> {
    Class isa;
}

+ (id)alloc;
+ (id)allocWithZone:(nullable NSZone *)zone NS_AUTOMATED_REFCOUNT_UNAVAILABLE;
+ (Class)class;
+ (BOOL)respondsToSelector:(SEL)selector;

/* The two methods a subclass must have. */
- (nullable NSMethodSignature *)methodSignatureForSelector:(SEL)selector NS_SWIFT_UNAVAILABLE("Swift has no NSInvocation");
- (void)forwardInvocation:(NSInvocation *)invocation NS_SWIFT_UNAVAILABLE("Swift has no NSInvocation");

- (void)dealloc;
- (void)finalize;
@property (readonly, copy) NSString *description;
@property (readonly, copy) NSString *debugDescription;
- (BOOL)allowsWeakReference NS_AUTOMATED_REFCOUNT_UNAVAILABLE;
- (BOOL)retainWeakReference NS_AUTOMATED_REFCOUNT_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END

#endif
