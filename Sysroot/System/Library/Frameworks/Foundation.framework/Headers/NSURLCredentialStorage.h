/* Where credentials are kept: for the session, or in the keychain. See
 * NSURLCredentialStorage in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLCREDENTIALSTORAGE_H
#define _SYSROOT_NS_URLCREDENTIALSTORAGE_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSURLProtectionSpace.h>

@class NSDictionary<KeyType, ObjectType>, NSString, NSURLCredential, NSURLCredentialStorageInternal, NSURLSessionTask;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLCredentialStorage)
@interface NSURLCredentialStorage : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSURLCredentialStorageInternal *_internal;
}

@property (class, readonly, strong) NSURLCredentialStorage *sharedCredentialStorage __attribute__((__swift_name__("shared")));

/* By user name. */
@property (readonly, copy) NSDictionary<NSURLProtectionSpace *, NSDictionary<NSString *, NSURLCredential *> *> *allCredentials;
- (nullable NSDictionary<NSString *, NSURLCredential *> *)credentialsForProtectionSpace:(NSURLProtectionSpace *)space;
- (void)setCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space
    NS_SWIFT_NAME(set(_:for:));
- (void)removeCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space;
- (void)removeCredential:(NSURLCredential *)credential
      forProtectionSpace:(NSURLProtectionSpace *)space
                 options:(nullable NSDictionary<NSString *, id> *)options;

/* The one used when nobody chooses. */
- (nullable NSURLCredential *)defaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space;
- (void)setDefaultCredential:(NSURLCredential *)credential forProtectionSpace:(NSURLProtectionSpace *)space;

@end

/* The same for a task, which a subclass may tell apart by its session. */
@interface NSURLCredentialStorage (NSURLSessionTaskAdditions)
- (void)getCredentialsForProtectionSpace:(NSURLProtectionSpace *)space
                                    task:(NSURLSessionTask *)task
                       completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSDictionary<NSString *, NSURLCredential *> *_Nullable credentials))done
    NS_SWIFT_NAME(getCredentials(for:task:completionHandler:)) NS_SWIFT_ASYNC_NAME(credentials(for:task:));
- (void)setCredential:(NSURLCredential *)credential
    forProtectionSpace:(NSURLProtectionSpace *)space
                  task:(NSURLSessionTask *)task
    NS_SWIFT_NAME(set(_:for:task:));
- (void)removeCredential:(NSURLCredential *)credential
      forProtectionSpace:(NSURLProtectionSpace *)space
                 options:(nullable NSDictionary<NSString *, id> *)options
                    task:(NSURLSessionTask *)task;
- (void)getDefaultCredentialForProtectionSpace:(NSURLProtectionSpace *)space
                                          task:(NSURLSessionTask *)task
                             completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLCredential *_Nullable credential))done;
- (void)setDefaultCredential:(NSURLCredential *)credential
          forProtectionSpace:(NSURLProtectionSpace *)space
                        task:(NSURLSessionTask *)task;
@end

FOUNDATION_EXPORT const NSNotificationName NSURLCredentialStorageChangedNotification;

/* An option of removing: from the person's other devices, too. */
FOUNDATION_EXPORT NSString *const NSURLCredentialStorageRemoveSynchronizableCredentials;

NS_ASSUME_NONNULL_END

#endif
