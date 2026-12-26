/* Where cookies are kept. See HTTPCookieStorage in Apple's Foundation
 * documentation. */
#ifndef _SYSROOT_NS_HTTPCOOKIESTORAGE_H
#define _SYSROOT_NS_HTTPCOOKIESTORAGE_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDate, NSHTTPCookie, NSHTTPCookieStorageInternal, NSSortDescriptor, NSString, NSURL,
    NSURLSessionTask;

NS_ASSUME_NONNULL_BEGIN

/* Whose cookies are taken. */
typedef NS_ENUM(NSUInteger, NSHTTPCookieAcceptPolicy) {
    NSHTTPCookieAcceptPolicyAlways = 0,
    NSHTTPCookieAcceptPolicyNever = 1,
    /* None of those of other sites a page loads from. */
    NSHTTPCookieAcceptPolicyOnlyFromMainDocumentDomain = 2
} NS_SWIFT_NAME(HTTPCookie.AcceptPolicy);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(HTTPCookieStorage)
@interface NSHTTPCookieStorage : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSHTTPCookieStorageInternal *_internal;
}

/* The app's, and the one it shares with its extensions. */
@property (class, readonly, strong) NSHTTPCookieStorage *sharedHTTPCookieStorage __attribute__((__swift_name__("shared")));
+ (NSHTTPCookieStorage *)sharedCookieStorageForGroupContainerIdentifier:(NSString *)identifier;
@property NSHTTPCookieAcceptPolicy cookieAcceptPolicy;

@property (nullable, readonly, copy) NSArray<NSHTTPCookie *> *cookies;
- (nullable NSArray<NSHTTPCookie *> *)cookiesForURL:(NSURL *)url;
- (NSArray<NSHTTPCookie *> *)sortedCookiesUsingDescriptors:(NSArray<NSSortDescriptor *> *)order;

- (void)setCookie:(NSHTTPCookie *)cookie;
- (void)setCookies:(NSArray<NSHTTPCookie *> *)cookies forURL:(nullable NSURL *)url mainDocumentURL:(nullable NSURL *)page;
- (void)deleteCookie:(NSHTTPCookie *)cookie;
- (void)removeCookiesSinceDate:(NSDate *)date;

@end

/* For a task, whose request says which page it is a part of. */
@interface NSHTTPCookieStorage (NSURLSessionTaskAdditions)
- (void)storeCookies:(NSArray<NSHTTPCookie *> *)cookies forTask:(NSURLSessionTask *)task;
- (void)getCookiesForTask:(NSURLSessionTask *)task
        completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSArray<NSHTTPCookie *> *_Nullable cookies))done;
@end

FOUNDATION_EXPORT const NSNotificationName NSHTTPCookieManagerAcceptPolicyChangedNotification;
FOUNDATION_EXPORT const NSNotificationName NSHTTPCookieManagerCookiesChangedNotification;

NS_ASSUME_NONNULL_END

#endif
