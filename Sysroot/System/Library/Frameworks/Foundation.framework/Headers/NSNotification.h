/* News of something that happened, and the center that passes it to whoever
 * asked. See NSNotification and NSNotificationCenter in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_NOTIFICATION_H
#define _SYSROOT_NS_NOTIFICATION_H

#include <Foundation/NSObject.h>

@class NSDictionary<KeyType, ObjectType>, NSOperationQueue, NSString;

typedef NSString *NSNotificationName NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(NSNotification.Name);

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT _SYSROOT_SWIFT_BRIDGED("Notification")
@interface NSNotification : NSObject <NSCopying, NSCoding>

/* What happened, to which object, and more about it. */
@property (readonly, copy) NSNotificationName name;
@property (nullable, readonly, retain) id object;
@property (nullable, readonly, copy) NSDictionary *userInfo;

- (instancetype)initWithName:(NSNotificationName)name
                      object:(nullable id)object
                    userInfo:(nullable NSDictionary *)userInfo NS_DESIGNATED_INITIALIZER;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;

@end

@interface NSNotification (NSNotificationCreation)
+ (instancetype)notificationWithName:(NSNotificationName)name object:(nullable id)object;
+ (instancetype)notificationWithName:(NSNotificationName)name
                              object:(nullable id)object
                            userInfo:(nullable NSDictionary *)userInfo;
- (instancetype)init NS_UNAVAILABLE;
@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(NotificationCenter)
@interface NSNotificationCenter : NSObject

/* The process's own. (The attribute is spelled out because clang drops the
 * implied _Nonnull of a property whose attribute comes from a macro.) */
@property (class, readonly, strong) NSNotificationCenter *defaultCenter __attribute__((__swift_name__("default")));

/* Asking: with a null name or object, for any. The block's observer is the
 * object returned; the block runs on the queue, or where the notification
 * was posted. */
- (void)addObserver:(id)observer
           selector:(SEL)selector
               name:(nullable NSNotificationName)name
             object:(nullable id)object;
- (id<NSObject>)addObserverForName:(nullable NSNotificationName)name
                            object:(nullable id)object
                             queue:(nullable NSOperationQueue *)queue
                        usingBlock:(void (NS_SWIFT_SENDABLE ^)(NSNotification *notification))block;
- (void)removeObserver:(id)observer;
- (void)removeObserver:(id)observer name:(nullable NSNotificationName)name object:(nullable id)object;

- (void)postNotification:(NSNotification *)notification;
- (void)postNotificationName:(NSNotificationName)name object:(nullable id)object
    NS_SWIFT_NAME(post(name:object:));
- (void)postNotificationName:(NSNotificationName)name
                      object:(nullable id)object
                    userInfo:(nullable NSDictionary *)userInfo
    NS_SWIFT_NAME(post(name:object:userInfo:));

@end

NS_ASSUME_NONNULL_END

#endif
