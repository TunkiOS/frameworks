/* How URLs of one kind are loaded: a class the app can add its own to. See
 * NSURLProtocol in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLPROTOCOL_H
#define _SYSROOT_NS_URLPROTOCOL_H

#include <Foundation/NSObject.h>
#include <Foundation/NSURLCache.h>

@class NSData, NSError, NSMutableURLRequest, NSString, NSURLAuthenticationChallenge, NSURLProtocol,
    NSURLProtocolInternal, NSURLRequest, NSURLResponse, NSURLSessionTask;

NS_ASSUME_NONNULL_BEGIN

/* Whom a protocol tells how far it is. */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLProtocolClient)
@protocol NSURLProtocolClient <NSObject>

- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveResponse:(NSURLResponse *)response cacheStoragePolicy:(NSURLCacheStoragePolicy)policy;
- (void)URLProtocol:(NSURLProtocol *)protocol didLoadData:(NSData *)data;
- (void)URLProtocolDidFinishLoading:(NSURLProtocol *)protocol;
- (void)URLProtocol:(NSURLProtocol *)protocol didFailWithError:(NSError *)error;

- (void)URLProtocol:(NSURLProtocol *)protocol
    wasRedirectedToRequest:(NSURLRequest *)request
          redirectResponse:(NSURLResponse *)response;
- (void)URLProtocol:(NSURLProtocol *)protocol cachedResponseIsValid:(NSCachedURLResponse *)response;

- (void)URLProtocol:(NSURLProtocol *)protocol didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)URLProtocol:(NSURLProtocol *)protocol didCancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;

@end

FOUNDATION_EXPORT NS_SWIFT_NAME(URLProtocol)
@interface NSURLProtocol : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSURLProtocolInternal *_internal;
}

/* The class registered last is asked first. */
+ (BOOL)registerClass:(Class)type;
+ (void)unregisterClass:(Class)type;

/* For a subclass to give: whether it takes a request, the form of it that
 * stands for all that are alike, and the loading. */
+ (BOOL)canInitWithRequest:(NSURLRequest *)request;
+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request;
+ (BOOL)requestIsCacheEquivalent:(NSURLRequest *)first toRequest:(NSURLRequest *)second;
- (void)startLoading;
- (void)stopLoading;

- (instancetype)initWithRequest:(NSURLRequest *)request
                 cachedResponse:(nullable NSCachedURLResponse *)response
                         client:(nullable id<NSURLProtocolClient>)client NS_DESIGNATED_INITIALIZER;
@property (readonly, copy) NSURLRequest *request;
@property (nullable, readonly, copy) NSCachedURLResponse *cachedResponse;
@property (nullable, readonly, retain) id<NSURLProtocolClient> client;

/* Notes on a request, for the protocol's own use. */
+ (nullable id)propertyForKey:(NSString *)key inRequest:(NSURLRequest *)request;
+ (void)setProperty:(id)value forKey:(NSString *)key inRequest:(NSMutableURLRequest *)request;
+ (void)removePropertyForKey:(NSString *)key inRequest:(NSMutableURLRequest *)request;

@end

/* For a session's task. */
@interface NSURLProtocol (NSURLSessionTaskAdditions)
+ (BOOL)canInitWithTask:(NSURLSessionTask *)task;
- (instancetype)initWithTask:(NSURLSessionTask *)task
              cachedResponse:(nullable NSCachedURLResponse *)response
                      client:(nullable id<NSURLProtocolClient>)client;
@property (nullable, readonly, copy) NSURLSessionTask *task;
@end

NS_ASSUME_NONNULL_END

#endif
