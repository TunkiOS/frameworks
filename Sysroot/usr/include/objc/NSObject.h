/* The root class, and the protocol of what every object does. See NSObject
 * in Apple's documentation of the Objective-C runtime. */
#ifndef _SYSROOT_OBJC_NSOBJECT_H
#define _SYSROOT_OBJC_NSOBJECT_H

#ifdef __OBJC__

#include <objc/NSObjCRuntime.h>
#include <objc/objc.h>

@class NSString, NSMethodSignature, NSInvocation;
struct _NSZone;

@protocol NSObject

/* Equal objects have equal hashes. */
- (BOOL)isEqual:(id)object;
@property (readonly) NSUInteger hash;

/* What it is. */
- (instancetype)self;
- (Class)class OBJC_SWIFT_UNAVAILABLE("use type(of:)");
@property (readonly) Class superclass;
- (BOOL)isKindOfClass:(Class _SYSROOT_SWIFT_NONNULL)type;
- (BOOL)isMemberOfClass:(Class _SYSROOT_SWIFT_NONNULL)type;
- (BOOL)isProxy;
@property (readonly, copy) NSString *_SYSROOT_SWIFT_NONNULL description;

/* What it can do, and doing it by name. */
- (BOOL)conformsToProtocol:(Protocol *_SYSROOT_SWIFT_NONNULL)protocol;
- (BOOL)respondsToSelector:(SEL)selector;
- (id)performSelector:(SEL)selector;
- (id)performSelector:(SEL)selector withObject:(id)argument;
- (id)performSelector:(SEL)selector withObject:(id)first withObject:(id)second;

/* Reference counting by hand. */
- (instancetype)retain OBJC_ARC_UNAVAILABLE;
- (oneway void)release OBJC_ARC_UNAVAILABLE;
- (instancetype)autorelease OBJC_ARC_UNAVAILABLE;
- (NSUInteger)retainCount OBJC_ARC_UNAVAILABLE;
- (struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;

@optional
@property (readonly, copy) NSString *_SYSROOT_SWIFT_NONNULL debugDescription;

@end

OBJC_EXPORT OBJC_ROOT_CLASS
@interface NSObject <NSObject> {
    Class isa OBJC_ISA_AVAILABILITY;
}

/* Called once for a class: when its image is loaded, and before its first
 * message. */
+ (void)load;
+ (void)initialize;

/* Making and ending an object. */
+ (instancetype)new OBJC_SWIFT_UNAVAILABLE("use an initializer");
+ (instancetype)alloc OBJC_SWIFT_UNAVAILABLE("use an initializer");
+ (instancetype)allocWithZone:(struct _NSZone *)zone OBJC_SWIFT_UNAVAILABLE("use an initializer");
- (instancetype _SYSROOT_SWIFT_NONNULL)init __attribute__((__objc_designated_initializer__));
- (void)dealloc OBJC_SWIFT_UNAVAILABLE("write a deinitializer");
- (void)finalize __attribute__((__deprecated__("there is no garbage collector")));

/* Copying, by -copyWithZone: and -mutableCopyWithZone:. A class is its own
 * copy. */
- (id _SYSROOT_SWIFT_NONNULL)copy;
- (id _SYSROOT_SWIFT_NONNULL)mutableCopy;
+ (id)copyWithZone:(struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;
+ (id)mutableCopyWithZone:(struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;

/* What the class is, and what its instances can do. */
+ (Class)class OBJC_SWIFT_UNAVAILABLE("write the class's name and .self");
+ (Class)superclass;
+ (BOOL)isSubclassOfClass:(Class _SYSROOT_SWIFT_NONNULL)type;
+ (BOOL)conformsToProtocol:(Protocol *_SYSROOT_SWIFT_NONNULL)protocol;
+ (BOOL)instancesRespondToSelector:(SEL)selector;
+ (NSUInteger)hash;
+ (NSString *_SYSROOT_SWIFT_NONNULL)description;
+ (NSString *_SYSROOT_SWIFT_NONNULL)debugDescription;

/* The code of a method. */
- (IMP)methodForSelector:(SEL)selector;
+ (IMP)instanceMethodForSelector:(SEL)selector;

/* A message the object has no method for: the class may add one, the object
 * may name another object or take the message as an invocation, and after
 * that it is an error. */
+ (BOOL)resolveClassMethod:(SEL)selector;
+ (BOOL)resolveInstanceMethod:(SEL)selector;
- (id)forwardingTargetForSelector:(SEL)selector;
- (NSMethodSignature *)methodSignatureForSelector:(SEL)selector OBJC_SWIFT_UNAVAILABLE("Swift has no NSInvocation");
+ (NSMethodSignature *)instanceMethodSignatureForSelector:(SEL)selector OBJC_SWIFT_UNAVAILABLE("Swift has no NSInvocation");
- (void)forwardInvocation:(NSInvocation *)invocation OBJC_SWIFT_UNAVAILABLE("Swift has no NSInvocation");
- (void)doesNotRecognizeSelector:(SEL)selector;

/* Whether weak references to it may be made and read. */
- (BOOL)allowsWeakReference OBJC_ARC_UNAVAILABLE;
- (BOOL)retainWeakReference OBJC_ARC_UNAVAILABLE;

@end

#endif

#endif
