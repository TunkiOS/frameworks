/* Loading a URL, before there were sessions. See NSURLConnection in Apple's
 * Foundation documentation. */
#ifndef _SYSROOT_NS_URLCONNECTION_H
#define _SYSROOT_NS_URLCONNECTION_H

#include <Foundation/NSObject.h>
#include <Foundation/NSRunLoop.h>

@class NSCachedURLResponse, NSData, NSError, NSInputStream, NSOperationQueue, NSURL, NSURLAuthenticationChallenge,
    NSURLConnectionInternal, NSURLProtectionSpace, NSURLRequest, NSURLResponse;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT
@interface NSURLConnection : NSObject
{
@private
    /* What the framework that implements the class keeps. */
    NSURLConnectionInternal *_internal;
}

/* The delegate is kept until the end. */
- (nullable instancetype)initWithRequest:(NSURLRequest *)request delegate:(nullable id)delegate startImmediately:(BOOL)start;
- (nullable instancetype)initWithRequest:(NSURLRequest *)request delegate:(nullable id)delegate;
+ (nullable NSURLConnection *)connectionWithRequest:(NSURLRequest *)request delegate:(nullable id)delegate;
+ (BOOL)canHandleRequest:(NSURLRequest *)request;
@property (readonly, copy) NSURLRequest *originalRequest;
/* The original, or what a redirection made of it. */
@property (readonly, copy) NSURLRequest *currentRequest;

- (void)start;
- (void)cancel;

/* The delegate is told from a run loop, or on a queue. */
- (void)scheduleInRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)unscheduleFromRunLoop:(NSRunLoop *)loop forMode:(NSRunLoopMode)mode;
- (void)setDelegateQueue:(nullable NSOperationQueue *)queue;

@end

/* Waiting for the whole of it, */
@interface NSURLConnection (NSURLConnectionSynchronousLoading)
+ (nullable NSData *)sendSynchronousRequest:(NSURLRequest *)request
                          returningResponse:(NSURLResponse *_Nullable *_Nullable)response
                                      error:(NSError **)error;
@end
/* or having it given to a block. */
@interface NSURLConnection (NSURLConnectionQueuedLoading)
+ (void)sendAsynchronousRequest:(NSURLRequest *)request
                          queue:(NSOperationQueue *)queue
              completionHandler:(void (^)(NSURLResponse *_Nullable response, NSData *_Nullable data, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
@end

/* What every delegate may answer, */
@protocol NSURLConnectionDelegate <NSObject>
@optional
- (void)connection:(NSURLConnection *)connection didFailWithError:(NSError *)error;
- (BOOL)connectionShouldUseCredentialStorage:(NSURLConnection *)connection;
- (void)connection:(NSURLConnection *)connection willSendRequestForAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
/* These are asked if the one before is not there. */
- (BOOL)connection:(NSURLConnection *)connection canAuthenticateAgainstProtectionSpace:(NSURLProtectionSpace *)space;
- (void)connection:(NSURLConnection *)connection didReceiveAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
- (void)connection:(NSURLConnection *)connection didCancelAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge;
@end

/* one that takes the data, */
@protocol NSURLConnectionDataDelegate <NSURLConnectionDelegate>
@optional
- (nullable NSURLRequest *)connection:(NSURLConnection *)connection
                      willSendRequest:(NSURLRequest *)request
                     redirectResponse:(nullable NSURLResponse *)response;
- (nullable NSInputStream *)connection:(NSURLConnection *)connection needNewBodyStream:(NSURLRequest *)request;
- (void)connection:(NSURLConnection *)connection
              didSendBodyData:(NSInteger)bytes
            totalBytesWritten:(NSInteger)written
    totalBytesExpectedToWrite:(NSInteger)expected;
- (void)connection:(NSURLConnection *)connection didReceiveResponse:(NSURLResponse *)response;
- (void)connection:(NSURLConnection *)connection didReceiveData:(NSData *)data;
- (nullable NSCachedURLResponse *)connection:(NSURLConnection *)connection willCacheResponse:(NSCachedURLResponse *)response;
- (void)connectionDidFinishLoading:(NSURLConnection *)connection;
@end

/* and one that is given a file. */
@protocol NSURLConnectionDownloadDelegate <NSURLConnectionDelegate>
@optional
- (void)connection:(NSURLConnection *)connection
          didWriteData:(long long)bytes
     totalBytesWritten:(long long)written
    expectedTotalBytes:(long long)expected;
- (void)connectionDidResumeDownloading:(NSURLConnection *)connection
                     totalBytesWritten:(long long)written
                    expectedTotalBytes:(long long)expected;
@required
- (void)connectionDidFinishDownloading:(NSURLConnection *)connection destinationURL:(NSURL *)file;
@end

NS_ASSUME_NONNULL_END

#endif
