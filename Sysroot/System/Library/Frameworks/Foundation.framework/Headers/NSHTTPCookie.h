/* What a server asks to be sent back. See HTTPCookie in Apple's Foundation
 * documentation, and RFC 6265. */
#ifndef _SYSROOT_NS_HTTPCOOKIE_H
#define _SYSROOT_NS_HTTPCOOKIE_H

#include <Foundation/NSObject.h>

@class NSArray<ObjectType>, NSDate, NSDictionary<KeyType, ObjectType>, NSHTTPCookieInternal, NSNumber, NSString,
    NSURL;

NS_ASSUME_NONNULL_BEGIN

typedef NSString *NSHTTPCookiePropertyKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(HTTPCookiePropertyKey);
typedef NSString *NSHTTPCookieStringPolicy NS_TYPED_ENUM NS_SWIFT_NAME(HTTPCookieStringPolicy);

/* The parts a cookie is made from. It has to have a name, a value, a path,
 * and a domain or the URL it came from. */
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieName;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieValue;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieDomain;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieOriginURL;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookiePath;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookiePort;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieVersion;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieComment;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieCommentURL;
/* How long it is kept. */
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieExpires;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieMaximumAge;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieDiscard;
/* Who may see it, and whether requests from other sites carry it. */
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieSecure;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieSetByJavaScript;
FOUNDATION_EXPORT const NSHTTPCookiePropertyKey NSHTTPCookieSameSitePolicy;
FOUNDATION_EXPORT const NSHTTPCookieStringPolicy NSHTTPCookieSameSiteLax;
FOUNDATION_EXPORT const NSHTTPCookieStringPolicy NSHTTPCookieSameSiteStrict;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(HTTPCookie)
@interface NSHTTPCookie : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSHTTPCookieInternal *_cookiePrivate;
}

- (nullable instancetype)initWithProperties:(NSDictionary<NSHTTPCookiePropertyKey, id> *)properties;
+ (nullable NSHTTPCookie *)cookieWithProperties:(NSDictionary<NSHTTPCookiePropertyKey, id> *)properties;
@property (nullable, readonly, copy) NSDictionary<NSHTTPCookiePropertyKey, id> *properties;

/* To the headers of a request, and from those of a response. */
+ (NSDictionary<NSString *, NSString *> *)requestHeaderFieldsWithCookies:(NSArray<NSHTTPCookie *> *)cookies;
+ (NSArray<NSHTTPCookie *> *)cookiesWithResponseHeaderFields:(NSDictionary<NSString *, NSString *> *)fields forURL:(NSURL *)url;

@property (readonly, copy) NSString *name;
@property (readonly, copy) NSString *value;
@property (readonly, copy) NSString *domain;
@property (readonly, copy) NSString *path;
@property (nullable, readonly, copy) NSArray<NSNumber *> *portList;
@property (nullable, readonly, copy) NSDate *expiresDate;
@property (readonly, getter=isSessionOnly) BOOL sessionOnly;
@property (readonly, getter=isSecure) BOOL secure;
@property (readonly, getter=isHTTPOnly) BOOL HTTPOnly;
@property (nullable, readonly, copy) NSHTTPCookieStringPolicy sameSitePolicy;
@property (readonly) NSUInteger version;
@property (nullable, readonly, copy) NSString *comment;
@property (nullable, readonly, copy) NSURL *commentURL;

@end

NS_ASSUME_NONNULL_END

#endif
