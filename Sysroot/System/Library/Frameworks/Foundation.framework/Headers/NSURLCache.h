/* Answers kept to be used again. See NSURLCache and NSCachedURLResponse in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLCACHE_H
#define _SYSROOT_NS_URLCACHE_H

#include <Foundation/NSObject.h>

@class NSCachedURLResponse, NSCachedURLResponseInternal, NSData, NSDate, NSDictionary, NSString, NSURL,
    NSURLCacheInternal, NSURLRequest, NSURLResponse, NSURLSessionDataTask;

NS_ASSUME_NONNULL_BEGIN

/* Where an answer may be kept. */
typedef NS_ENUM(NSUInteger, NSURLCacheStoragePolicy) {
    NSURLCacheStorageAllowed,
    NSURLCacheStorageAllowedInMemoryOnly,
    NSURLCacheStorageNotAllowed
} NS_SWIFT_NAME(URLCache.StoragePolicy);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(CachedURLResponse)
@interface NSCachedURLResponse : NSObject <NSSecureCoding, NSCopying>
{
@private
    /* What the framework that implements the class keeps. */
    NSCachedURLResponseInternal *_internal;
}

- (instancetype)initWithResponse:(NSURLResponse *)response data:(NSData *)data;
- (instancetype)initWithResponse:(NSURLResponse *)response
                            data:(NSData *)data
                        userInfo:(nullable NSDictionary *)userInfo
                   storagePolicy:(NSURLCacheStoragePolicy)policy;
@property (readonly, copy) NSURLResponse *response;
@property (readonly, copy) NSData *data;
@property (nullable, readonly, copy) NSDictionary *userInfo;
@property (readonly) NSURLCacheStoragePolicy storagePolicy;

@end

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLCache)
@interface NSURLCache : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSURLCacheInternal *_internal;
}

/* The one used unless a session has its own. */
@property (class, strong) NSURLCache *sharedURLCache __attribute__((__swift_name__("shared")));

/* Capacities are in bytes. */
- (instancetype)initWithMemoryCapacity:(NSUInteger)memory diskCapacity:(NSUInteger)disk diskPath:(nullable NSString *)path;
- (instancetype)initWithMemoryCapacity:(NSUInteger)memory diskCapacity:(NSUInteger)disk directoryURL:(nullable NSURL *)directory NS_REFINED_FOR_SWIFT;
@property NSUInteger memoryCapacity;
@property NSUInteger diskCapacity;
@property (readonly) NSUInteger currentMemoryUsage;
@property (readonly) NSUInteger currentDiskUsage;

- (nullable NSCachedURLResponse *)cachedResponseForRequest:(NSURLRequest *)request;
- (void)storeCachedResponse:(NSCachedURLResponse *)response forRequest:(NSURLRequest *)request;
- (void)removeCachedResponseForRequest:(NSURLRequest *)request;
- (void)removeCachedResponsesSinceDate:(NSDate *)date;
- (void)removeAllCachedResponses;

@end

/* The same for a session's task. */
@interface NSURLCache (NSURLSessionTaskAdditions)
- (void)getCachedResponseForDataTask:(NSURLSessionDataTask *)task
                   completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSCachedURLResponse *_Nullable response))done;
- (void)storeCachedResponse:(NSCachedURLResponse *)response forDataTask:(NSURLSessionDataTask *)task;
- (void)removeCachedResponseForDataTask:(NSURLSessionDataTask *)task;
@end

NS_ASSUME_NONNULL_END

#endif
