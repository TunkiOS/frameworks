/* What to load, and how. See NSURLRequest and NSMutableURLRequest in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLREQUEST_H
#define _SYSROOT_NS_URLREQUEST_H

#include <Foundation/NSDate.h>
#include <Foundation/NSObject.h>

@class NSData, NSDictionary<KeyType, ObjectType>, NSInputStream, NSString, NSURL, NSURLRequestInternal;

NS_ASSUME_NONNULL_BEGIN

/* When an answer that was kept will do. */
typedef NS_ENUM(NSUInteger, NSURLRequestCachePolicy) {
    /* As the protocol says, which for HTTP is RFC 9111. */
    NSURLRequestUseProtocolCachePolicy = 0,
    /* Never, here or on the way, */
    NSURLRequestReloadIgnoringLocalCacheData = 1,
    NSURLRequestReloadIgnoringLocalAndRemoteCacheData = 4,
    NSURLRequestReloadIgnoringCacheData = NSURLRequestReloadIgnoringLocalCacheData,
    /* whatever its age, */
    NSURLRequestReturnCacheDataElseLoad = 2,
    NSURLRequestReturnCacheDataDontLoad = 3,
    /* or if the server says it still holds. */
    NSURLRequestReloadRevalidatingCacheData = 5
} NS_SWIFT_NAME(NSURLRequest.CachePolicy);

/* What the traffic is for, by which the system ranks it. */
typedef NS_ENUM(NSUInteger, NSURLRequestNetworkServiceType) {
    NSURLNetworkServiceTypeDefault NS_SWIFT_NAME(default) = 0,
    NSURLNetworkServiceTypeVoIP NS_SWIFT_NAME(voip) = 1,
    NSURLNetworkServiceTypeVideo NS_SWIFT_NAME(video) = 2,
    NSURLNetworkServiceTypeBackground NS_SWIFT_NAME(background) = 3,
    NSURLNetworkServiceTypeVoice NS_SWIFT_NAME(voice) = 4,
    NSURLNetworkServiceTypeResponsiveData NS_SWIFT_NAME(responsiveData) = 6,
    NSURLNetworkServiceTypeAVStreaming NS_SWIFT_NAME(avStreaming) = 8,
    NSURLNetworkServiceTypeResponsiveAV NS_SWIFT_NAME(responsiveAV) = 9,
    NSURLNetworkServiceTypeCallSignaling NS_SWIFT_NAME(callSignaling) = 11
} NS_SWIFT_NAME(NSURLRequest.NetworkServiceType);

/* Who chose the address: the app's developer, or the person using it. */
typedef NS_ENUM(NSUInteger, NSURLRequestAttribution) {
    NSURLRequestAttributionDeveloper = 0,
    NSURLRequestAttributionUser = 1
} NS_SWIFT_NAME(NSURLRequest.Attribution);

FOUNDATION_EXPORT __attribute__((__swift_bridge__("URLRequest")))
@interface NSURLRequest : NSObject <NSSecureCoding, NSCopying, NSMutableCopying>
{
@private
    /* What the framework that implements the class keeps. */
    NSURLRequestInternal *_internal;
}

- (instancetype)initWithURL:(NSURL *)url;
- (instancetype)initWithURL:(NSURL *)url
                cachePolicy:(NSURLRequestCachePolicy)policy
            timeoutInterval:(NSTimeInterval)timeout NS_DESIGNATED_INITIALIZER;
+ (instancetype)requestWithURL:(NSURL *)url;
+ (instancetype)requestWithURL:(NSURL *)url
                   cachePolicy:(NSURLRequestCachePolicy)policy
               timeoutInterval:(NSTimeInterval)timeout;

@property (nullable, readonly, copy) NSURL *URL;
@property (readonly) NSURLRequestCachePolicy cachePolicy;
@property (readonly) NSTimeInterval timeoutInterval;
/* The page the request is a part of. */
@property (nullable, readonly, copy) NSURL *mainDocumentURL;
@property (readonly) NSURLRequestNetworkServiceType networkServiceType;
@property (readonly) NSURLRequestAttribution attribution;

/* Which networks will do, and what is known of the server. */
@property (readonly) BOOL allowsCellularAccess;
@property (readonly) BOOL allowsExpensiveNetworkAccess;
@property (readonly) BOOL allowsConstrainedNetworkAccess;
@property (readonly) BOOL assumesHTTP3Capable;
@property (readonly) BOOL allowsUltraConstrainedNetworkAccess;
@property (readonly) BOOL requiresDNSSECValidation;
@property (readonly) BOOL allowsPersistentDNS;
@property (nullable, readonly, copy) NSString *cookiePartitionIdentifier;

@end

FOUNDATION_EXPORT NS_SWIFT_NONSENDABLE
@interface NSMutableURLRequest : NSURLRequest

@property (nullable, copy) NSURL *URL;
@property NSURLRequestCachePolicy cachePolicy;
@property NSTimeInterval timeoutInterval;
@property (nullable, copy) NSURL *mainDocumentURL;
@property NSURLRequestNetworkServiceType networkServiceType;
@property NSURLRequestAttribution attribution;
@property BOOL allowsCellularAccess;
@property BOOL allowsExpensiveNetworkAccess;
@property BOOL allowsConstrainedNetworkAccess;
@property BOOL assumesHTTP3Capable;
@property BOOL allowsUltraConstrainedNetworkAccess;
@property BOOL requiresDNSSECValidation;
@property BOOL allowsPersistentDNS;
@property (nullable, copy) NSString *cookiePartitionIdentifier;

@end

/* The parts of HTTP's requests (RFC 9110). */
@interface NSURLRequest (NSHTTPURLRequest)

@property (nullable, readonly, copy) NSString *HTTPMethod;
@property (nullable, readonly, copy) NSDictionary<NSString *, NSString *> *allHTTPHeaderFields;
/* Whatever the case of the header's name. */
- (nullable NSString *)valueForHTTPHeaderField:(NSString *)field;
@property (nullable, readonly, copy) NSData *HTTPBody;
@property (nullable, readonly, retain) NSInputStream *HTTPBodyStream;
@property (readonly) BOOL HTTPShouldHandleCookies;
@property (readonly) BOOL HTTPShouldUsePipelining;

@end

@interface NSMutableURLRequest (NSMutableHTTPURLRequest)

@property (copy) NSString *HTTPMethod;
@property (nullable, copy) NSDictionary<NSString *, NSString *> *allHTTPHeaderFields;
/* In place of the header's value, or after it and a comma. */
- (void)setValue:(nullable NSString *)value forHTTPHeaderField:(NSString *)field;
- (void)addValue:(NSString *)value forHTTPHeaderField:(NSString *)field;
@property (nullable, copy) NSData *HTTPBody;
@property (nullable, retain) NSInputStream *HTTPBodyStream;
@property BOOL HTTPShouldHandleCookies;
@property BOOL HTTPShouldUsePipelining;

@end

NS_ASSUME_NONNULL_END

#endif
