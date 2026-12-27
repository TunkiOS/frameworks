/* Loading URLs: a session, its tasks, and the delegates that follow them.
 * See "URL Loading System" in Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_URLSESSION_H
#define _SYSROOT_NS_URLSESSION_H

#include <Foundation/NSHTTPCookieStorage.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSProgress.h>
#include <Foundation/NSURLRequest.h>
/* The versions of TLS are named by the Security framework. */
#if __has_include(<Security/SecProtocolTypes.h>)
#include <Security/SecProtocolTypes.h>
#endif
#if __has_include(<Security/SecureTransport.h>)
#include <Security/SecureTransport.h>
#endif

@class NSArray<ObjectType>, NSCachedURLResponse, NSData, NSDate, NSDateInterval, NSDictionary, NSError, NSHTTPURLResponse,
    NSInputStream, NSNetService, NSNumber, NSOperationQueue, NSOutputStream, NSString, NSURL, NSURLAuthenticationChallenge,
    NSURLCache, NSURLCredential, NSURLCredentialStorage, NSURLResponse, NSURLSessionConfiguration, NSURLSessionDataTask,
    NSURLSessionDownloadTask, NSURLSessionStreamTask, NSURLSessionTask, NSURLSessionTaskMetrics, NSURLSessionUploadTask,
    NSURLSessionWebSocketTask;
@protocol NSURLSessionDelegate, NSURLSessionTaskDelegate;

NS_ASSUME_NONNULL_BEGIN

/* The size of a body whose length is not known. */
FOUNDATION_EXPORT const int64_t NSURLSessionTransferSizeUnknown;

/* In a failed task's error: what -downloadTaskWithResumeData: or
 * -uploadTaskWithResumeData: takes to go on from where it stopped. */
FOUNDATION_EXPORT NSString *const NSURLSessionDownloadTaskResumeData;
FOUNDATION_EXPORT NSString *const NSURLSessionUploadTaskResumeData;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSession)
@interface NSURLSession : NSObject

/* The one every part of the app may use, with no delegate. */
@property (class, readonly, strong) NSURLSession *sharedSession __attribute__((__swift_name__("shared")));

/* The delegate is kept until the session is invalidated. */
+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration;
+ (NSURLSession *)sessionWithConfiguration:(NSURLSessionConfiguration *)configuration
                                  delegate:(nullable id<NSURLSessionDelegate>)delegate
                             delegateQueue:(nullable NSOperationQueue *)queue;
@property (readonly, copy) NSURLSessionConfiguration *configuration;
@property (nullable, readonly, retain) id<NSURLSessionDelegate> delegate;
@property (readonly, retain) NSOperationQueue *delegateQueue;
@property (nullable, copy) NSString *sessionDescription;

/* Ending it: after the tasks it has, or at once. */
- (void)finishTasksAndInvalidate;
- (void)invalidateAndCancel;

/* Writing out what is only in memory, or forgetting it all: cookies, the
 * cache, credentials. Either way new requests use new connections. */
- (void)flushWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(void))done;
- (void)resetWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(void))done;

/* The tasks that are not finished. */
- (void)getTasksWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSArray<NSURLSessionDataTask *> *data,
                                                                   NSArray<NSURLSessionUploadTask *> *uploads,
                                                                   NSArray<NSURLSessionDownloadTask *> *downloads))done
    NS_SWIFT_ASYNC_NAME(getter:tasks());
- (void)getAllTasksWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSArray<__kindof NSURLSessionTask *> *tasks))done
    NS_SWIFT_ASYNC_NAME(getter:allTasks());

/* Tasks that tell the delegate. Each starts suspended. */
- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request;
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url;
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromFile:(NSURL *)file;
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request fromData:(NSData *)body;
- (NSURLSessionUploadTask *)uploadTaskWithStreamedRequest:(NSURLRequest *)request;
- (NSURLSessionUploadTask *)uploadTaskWithResumeData:(NSData *)data;
- (NSURLSessionDownloadTask *)downloadTaskWithRequest:(NSURLRequest *)request;
- (NSURLSessionDownloadTask *)downloadTaskWithURL:(NSURL *)url;
- (NSURLSessionDownloadTask *)downloadTaskWithResumeData:(NSData *)data;

/* A plain connection, and a web socket (RFC 6455). */
- (NSURLSessionStreamTask *)streamTaskWithHostName:(NSString *)host port:(NSInteger)port;
- (NSURLSessionStreamTask *)streamTaskWithNetService:(NSNetService *)service;
- (NSURLSessionWebSocketTask *)webSocketTaskWithURL:(NSURL *)url;
- (NSURLSessionWebSocketTask *)webSocketTaskWithURL:(NSURL *)url protocols:(NSArray<NSString *> *)protocols;
- (NSURLSessionWebSocketTask *)webSocketTaskWithRequest:(NSURLRequest *)request;

- (instancetype)init API_DEPRECATED("Use +[NSURLSession sessionWithConfiguration:] or a method of a session", macos(10.9, 10.15), ios(7.0, 13.0));
+ (instancetype)new NS_UNAVAILABLE;

@end

/* Tasks that call a block when they are done. A download's file is deleted
 * when the block returns. Swift's async versions are written in Swift. */
@interface NSURLSession (NSURLSessionAsynchronousConvenience)

- (NSURLSessionDataTask *)dataTaskWithRequest:(NSURLRequest *)request
                            completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionDataTask *)dataTaskWithURL:(NSURL *)url
                        completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request
                                         fromFile:(NSURL *)file
                                completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionUploadTask *)uploadTaskWithRequest:(NSURLRequest *)request
                                         fromData:(nullable NSData *)body
                                completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionUploadTask *)uploadTaskWithResumeData:(NSData *)data
                                   completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionDownloadTask *)downloadTaskWithRequest:(NSURLRequest *)request
                                    completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURL *_Nullable file, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionDownloadTask *)downloadTaskWithURL:(NSURL *)url
                                completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURL *_Nullable file, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;
- (NSURLSessionDownloadTask *)downloadTaskWithResumeData:(NSData *)data
                                       completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURL *_Nullable file, NSURLResponse *_Nullable response, NSError *_Nullable error))done
    NS_SWIFT_DISABLE_ASYNC;

@end

typedef NS_ENUM(NSInteger, NSURLSessionTaskState) {
    NSURLSessionTaskStateRunning = 0,
    NSURLSessionTaskStateSuspended = 1,
    NSURLSessionTaskStateCanceling = 2,
    NSURLSessionTaskStateCompleted = 3
} NS_SWIFT_NAME(URLSessionTask.State);

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionTask)
@interface NSURLSessionTask : NSObject <NSCopying, NSProgressReporting>

@property (readonly) NSUInteger taskIdentifier;
@property (nullable, copy) NSString *taskDescription;
@property (nullable, readonly, copy) NSURLRequest *originalRequest;
/* The original, or what a redirection made of it. */
@property (nullable, readonly, copy) NSURLRequest *currentRequest;
@property (nullable, readonly, copy) NSURLResponse *response;
@property (nullable, readonly, copy) NSError *error;

/* The task's own, asked before the session's. */
@property (nullable, retain) id<NSURLSessionTaskDelegate> delegate;

/* Bytes, of bodies. */
@property (readonly) int64_t countOfBytesReceived;
@property (readonly) int64_t countOfBytesSent;
@property (readonly) int64_t countOfBytesExpectedToSend;
@property (readonly) int64_t countOfBytesExpectedToReceive;
/* What the app expects, by which the system plans. */
@property int64_t countOfBytesClientExpectsToSend;
@property int64_t countOfBytesClientExpectsToReceive;
@property (readonly, strong) NSProgress *progress;

/* A task runs only after -resume. */
@property (readonly) NSURLSessionTaskState state;
- (void)resume;
- (void)suspend;
- (void)cancel;
/* From 0 to 1; not after -resume with HTTP/1.1. */
@property float priority;
@property (nullable, copy) NSDate *earliestBeginDate;
/* Whether a part of the body is of use before the rest. */
@property BOOL prefersIncrementalDelivery;

@end

FOUNDATION_EXPORT const float NSURLSessionTaskPriorityDefault NS_SWIFT_NAME(URLSessionTask.defaultPriority);
FOUNDATION_EXPORT const float NSURLSessionTaskPriorityLow NS_SWIFT_NAME(URLSessionTask.lowPriority);
FOUNDATION_EXPORT const float NSURLSessionTaskPriorityHigh NS_SWIFT_NAME(URLSessionTask.highPriority);

/* A task that gives the body as data, */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionDataTask)
@interface NSURLSessionDataTask : NSURLSessionTask
@end

/* the same with a body to send, */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionUploadTask)
@interface NSURLSessionUploadTask : NSURLSessionDataTask
- (void)cancelByProducingResumeData:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data))done
    NS_SWIFT_ASYNC_NAME(cancelByProducingResumeData());
@end

/* and one that writes the body to a file. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionDownloadTask)
@interface NSURLSessionDownloadTask : NSURLSessionTask
- (void)cancelByProducingResumeData:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable data))done
    NS_SWIFT_ASYNC_NAME(cancelByProducingResumeData());
@end

/* A connection that is read and written with no protocol of its own. Reads
 * are done one after another, and so are writes. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionStreamTask)
@interface NSURLSessionStreamTask : NSURLSessionTask

- (void)readDataOfMinLength:(NSUInteger)least
                  maxLength:(NSUInteger)most
                    timeout:(NSTimeInterval)seconds
          completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSData *_Nullable_result data, BOOL ended, NSError *_Nullable error))done;
- (void)writeData:(NSData *)data
              timeout:(NSTimeInterval)seconds
    completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done;
- (void)closeRead;
- (void)closeWrite;
/* The delegate is given streams, and the task is over. */
- (void)captureStreams;
- (void)startSecureConnection;
- (void)stopSecureConnection;

@end

/* A web socket's messages, */
typedef NS_ENUM(NSInteger, NSURLSessionWebSocketMessageType) {
    NSURLSessionWebSocketMessageTypeData = 0,
    NSURLSessionWebSocketMessageTypeString = 1
} NS_REFINED_FOR_SWIFT;

FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_REFINED_FOR_SWIFT
@interface NSURLSessionWebSocketMessage : NSObject
- (instancetype)initWithData:(NSData *)data NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithString:(NSString *)string NS_DESIGNATED_INITIALIZER;
@property (readonly) NSURLSessionWebSocketMessageType type;
@property (nullable, readonly, copy) NSData *data;
@property (nullable, readonly, copy) NSString *string;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/* the codes with which it closes (RFC 6455, section 7.4.1), */
typedef NS_ENUM(NSInteger, NSURLSessionWebSocketCloseCode) {
    /* It is still open. */
    NSURLSessionWebSocketCloseCodeInvalid = 0,
    NSURLSessionWebSocketCloseCodeNormalClosure = 1000,
    NSURLSessionWebSocketCloseCodeGoingAway = 1001,
    NSURLSessionWebSocketCloseCodeProtocolError = 1002,
    NSURLSessionWebSocketCloseCodeUnsupportedData = 1003,
    NSURLSessionWebSocketCloseCodeNoStatusReceived = 1005,
    NSURLSessionWebSocketCloseCodeAbnormalClosure = 1006,
    NSURLSessionWebSocketCloseCodeInvalidFramePayloadData = 1007,
    NSURLSessionWebSocketCloseCodePolicyViolation = 1008,
    NSURLSessionWebSocketCloseCodeMessageTooBig = 1009,
    NSURLSessionWebSocketCloseCodeMandatoryExtensionMissing = 1010,
    NSURLSessionWebSocketCloseCodeInternalServerError = 1011,
    NSURLSessionWebSocketCloseCodeTLSHandshakeFailure = 1015
} NS_SWIFT_NAME(URLSessionWebSocketTask.CloseCode);

/* and the task. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionWebSocketTask)
@interface NSURLSessionWebSocketTask : NSURLSessionTask
- (void)sendMessage:(NSURLSessionWebSocketMessage *)message
    completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))done NS_REFINED_FOR_SWIFT;
/* One message; for the next, ask again. */
- (void)receiveMessageWithCompletionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLSessionWebSocketMessage *_Nullable message, NSError *_Nullable error))done
    NS_REFINED_FOR_SWIFT;
- (void)sendPingWithPongReceiveHandler:(void (NS_SWIFT_SENDABLE ^)(NSError *_Nullable error))answered NS_SWIFT_NAME(sendPing(pongReceiveHandler:));
- (void)cancelWithCloseCode:(NSURLSessionWebSocketCloseCode)code reason:(nullable NSData *)reason;
@property (readonly) NSURLSessionWebSocketCloseCode closeCode;
@property (nullable, readonly, copy) NSData *closeReason;
@property NSInteger maximumMessageSize;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;
@end

/* How a session loads. A session copies it when it is made. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionConfiguration)
@interface NSURLSessionConfiguration : NSObject <NSCopying>

/* With the shared cache and cookies, with none kept, or run by the system
 * while the app does not. */
@property (class, readonly, strong) NSURLSessionConfiguration *defaultSessionConfiguration __attribute__((__swift_name__("default")));
@property (class, readonly, strong) NSURLSessionConfiguration *ephemeralSessionConfiguration __attribute__((__swift_name__("ephemeral")));
+ (NSURLSessionConfiguration *)backgroundSessionConfigurationWithIdentifier:(NSString *)identifier NS_SWIFT_NAME(background(withIdentifier:));
@property (nullable, readonly, copy) NSString *identifier;

/* What requests have unless they say otherwise. */
@property NSURLRequestCachePolicy requestCachePolicy;
@property NSURLRequestNetworkServiceType networkServiceType;
@property (nullable, copy) NSDictionary *HTTPAdditionalHeaders;
@property BOOL allowsCellularAccess;
@property BOOL allowsExpensiveNetworkAccess;
@property BOOL allowsConstrainedNetworkAccess;
@property BOOL allowsUltraConstrainedNetworkAccess;
@property BOOL requiresDNSSECValidation;
@property BOOL enablesEarlyData;

/* Which TLS (RFC 8446) will do. */
#if __has_include(<Security/SecProtocolTypes.h>)
@property tls_protocol_version_t TLSMinimumSupportedProtocolVersion;
@property tls_protocol_version_t TLSMaximumSupportedProtocolVersion;
#endif
/* The same as Secure Transport numbers them, deprecated. */
#if __has_include(<Security/SecureTransport.h>)
@property SSLProtocol TLSMinimumSupportedProtocol;
@property SSLProtocol TLSMaximumSupportedProtocol;
#endif
/* As the CFNetwork and SystemConfiguration keys have it. */
@property (nullable, copy) NSDictionary *connectionProxyDictionary;

/* Waiting: for a network, for more data, for the whole. */
@property BOOL waitsForConnectivity;
@property NSTimeInterval timeoutIntervalForRequest;
@property NSTimeInterval timeoutIntervalForResource;

@property NSInteger HTTPMaximumConnectionsPerHost;
@property BOOL HTTPShouldUsePipelining;
@property BOOL usesClassicLoadingMode;

/* Where the session keeps things; nil for nowhere. */
@property (nullable, retain) NSURLCache *URLCache;
@property (nullable, retain) NSURLCredentialStorage *URLCredentialStorage;
@property (nullable, retain) NSHTTPCookieStorage *HTTPCookieStorage;
@property NSHTTPCookieAcceptPolicy HTTPCookieAcceptPolicy;
@property BOOL HTTPShouldSetCookies;

/* For one in the background: whether the system picks the time, whether it
 * starts the app when it is done, and the container it shares. */
@property (getter=isDiscretionary) BOOL discretionary;
@property BOOL sessionSendsLaunchEvents;
@property (nullable, copy) NSString *sharedContainerIdentifier;
@property BOOL shouldUseExtendedBackgroundIdleMode;

/* The classes asked before the system's own. */
@property (nullable, copy) NSArray<Class> *protocolClasses;

@end

/* The name of +backgroundSessionConfigurationWithIdentifier: before. */
@interface NSURLSessionConfiguration (NSURLSessionDeprecated)
+ (NSURLSessionConfiguration *)backgroundSessionConfiguration:(NSString *)identifier;
@end

/* What a task did: where the answer came from, */
typedef NS_ENUM(NSInteger, NSURLSessionTaskMetricsResourceFetchType) {
    NSURLSessionTaskMetricsResourceFetchTypeUnknown,
    NSURLSessionTaskMetricsResourceFetchTypeNetworkLoad,
    NSURLSessionTaskMetricsResourceFetchTypeServerPush,
    NSURLSessionTaskMetricsResourceFetchTypeLocalCache
} NS_SWIFT_NAME(URLSessionTaskMetrics.ResourceFetchType);

/* how the server's address was found, */
typedef NS_ENUM(NSInteger, NSURLSessionTaskMetricsDomainResolutionProtocol) {
    NSURLSessionTaskMetricsDomainResolutionProtocolUnknown,
    NSURLSessionTaskMetricsDomainResolutionProtocolUDP NS_SWIFT_NAME(udp),
    NSURLSessionTaskMetricsDomainResolutionProtocolTCP NS_SWIFT_NAME(tcp),
    NSURLSessionTaskMetricsDomainResolutionProtocolTLS NS_SWIFT_NAME(tls),
    NSURLSessionTaskMetricsDomainResolutionProtocolHTTPS NS_SWIFT_NAME(https)
} NS_SWIFT_NAME(URLSessionTaskMetrics.DomainResolutionProtocol);

/* whether the request went out with the start of the connection (RFC 8446,
 * section 2.3), */
typedef NS_ENUM(NSInteger, NSURLSessionTaskMetricsEarlyDataStatus) {
    NSURLSessionTaskMetricsEarlyDataStatusNotAttempted,
    NSURLSessionTaskMetricsEarlyDataStatusAttempted,
    NSURLSessionTaskMetricsEarlyDataStatusAttemptedAndAccepted
};

/* one request and its answer, */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionTaskTransactionMetrics)
@interface NSURLSessionTaskTransactionMetrics : NSObject

@property (readonly, copy) NSURLRequest *request;
@property (nullable, readonly, copy) NSURLResponse *response;
@property (readonly, assign) NSURLSessionTaskMetricsResourceFetchType resourceFetchType;

/* When: nil for a step that was not needed. */
@property (nullable, readonly, copy) NSDate *fetchStartDate;
@property (nullable, readonly, copy) NSDate *domainLookupStartDate;
@property (nullable, readonly, copy) NSDate *domainLookupEndDate;
@property (nullable, readonly, copy) NSDate *connectStartDate;
@property (nullable, readonly, copy) NSDate *secureConnectionStartDate;
@property (nullable, readonly, copy) NSDate *secureConnectionEndDate;
@property (nullable, readonly, copy) NSDate *connectEndDate;
@property (nullable, readonly, copy) NSDate *requestStartDate;
@property (nullable, readonly, copy) NSDate *requestEndDate;
@property (nullable, readonly, copy) NSDate *responseStartDate;
@property (nullable, readonly, copy) NSDate *responseEndDate;

/* How much. */
@property (readonly) int64_t countOfRequestHeaderBytesSent;
@property (readonly) int64_t countOfRequestBodyBytesSent;
@property (readonly) int64_t countOfRequestBodyBytesBeforeEncoding;
@property (readonly) int64_t countOfResponseHeaderBytesReceived;
@property (readonly) int64_t countOfResponseBodyBytesReceived;
@property (readonly) int64_t countOfResponseBodyBytesAfterDecoding;

/* Over what. The numbers of TLS are those of RFC 8446. */
@property (nullable, readonly, copy) NSString *networkProtocolName;
@property (nullable, readonly, copy) NSString *localAddress;
@property (nullable, readonly, copy) NSNumber *localPort __attribute__((__swift_private__));
@property (nullable, readonly, copy) NSString *remoteAddress;
@property (nullable, readonly, copy) NSNumber *remotePort __attribute__((__swift_private__));
@property (nullable, readonly, copy) NSNumber *negotiatedTLSProtocolVersion __attribute__((__swift_private__));
@property (nullable, readonly, copy) NSNumber *negotiatedTLSCipherSuite __attribute__((__swift_private__));
@property (readonly) NSURLSessionTaskMetricsDomainResolutionProtocol domainResolutionProtocol;
@property (readonly) NSURLSessionTaskMetricsEarlyDataStatus earlyDataStatus;
@property (readonly, assign, getter=isProxyConnection) BOOL proxyConnection;
@property (readonly, assign, getter=isReusedConnection) BOOL reusedConnection;
@property (readonly, getter=isCellular) BOOL cellular;
@property (readonly, getter=isExpensive) BOOL expensive;
@property (readonly, getter=isConstrained) BOOL constrained;
@property (readonly, getter=isMultipath) BOOL multipath;

@end

/* and all of them. */
FOUNDATION_EXPORT NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionTaskMetrics)
@interface NSURLSessionTaskMetrics : NSObject
@property (readonly, copy) NSArray<NSURLSessionTaskTransactionMetrics *> *transactionMetrics;
@property (readonly, copy) NSDateInterval *taskInterval;
@property (readonly, assign) NSUInteger redirectCount;
@end

/* A delegate's answers. */
typedef NS_ENUM(NSInteger, NSURLSessionDelayedRequestDisposition) {
    NSURLSessionDelayedRequestContinueLoading = 0,
    NSURLSessionDelayedRequestUseNewRequest = 1,
    NSURLSessionDelayedRequestCancel = 2
} NS_SWIFT_NAME(URLSession.DelayedRequestDisposition);

typedef NS_ENUM(NSInteger, NSURLSessionAuthChallengeDisposition) {
    NSURLSessionAuthChallengeUseCredential = 0,
    NSURLSessionAuthChallengePerformDefaultHandling = 1,
    NSURLSessionAuthChallengeCancelAuthenticationChallenge = 2,
    NSURLSessionAuthChallengeRejectProtectionSpace = 3
} NS_SWIFT_NAME(URLSession.AuthChallengeDisposition);

typedef NS_ENUM(NSInteger, NSURLSessionResponseDisposition) {
    NSURLSessionResponseCancel = 0,
    NSURLSessionResponseAllow = 1,
    NSURLSessionResponseBecomeDownload = 2,
    NSURLSessionResponseBecomeStream = 3
} NS_SWIFT_NAME(URLSession.ResponseDisposition);

/* Of the session, */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionDelegate)
@protocol NSURLSessionDelegate <NSObject>
@optional
- (void)URLSession:(NSURLSession *)session didBecomeInvalidWithError:(nullable NSError *)error;
- (void)URLSession:(NSURLSession *)session
    didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
      completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *_Nullable credential))answer;
/* The app was started to hear of a background session, and has. */
- (void)URLSessionDidFinishEventsForBackgroundURLSession:(NSURLSession *)session;
@end

/* of every task, */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionTaskDelegate)
@protocol NSURLSessionTaskDelegate <NSURLSessionDelegate>
@optional
- (void)URLSession:(NSURLSession *)session didCreateTask:(NSURLSessionTask *)task;
/* Its earliest date has come. */
- (void)URLSession:(NSURLSession *)session
                       task:(NSURLSessionTask *)task
    willBeginDelayedRequest:(NSURLRequest *)request
          completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLSessionDelayedRequestDisposition disposition, NSURLRequest *_Nullable request))answer;
- (void)URLSession:(NSURLSession *)session taskIsWaitingForConnectivity:(NSURLSessionTask *)task;
- (void)URLSession:(NSURLSession *)session
                          task:(NSURLSessionTask *)task
    willPerformHTTPRedirection:(NSHTTPURLResponse *)response
                    newRequest:(NSURLRequest *)request
             completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLRequest *_Nullable request))answer;
- (void)URLSession:(NSURLSession *)session
                   task:(NSURLSessionTask *)task
    didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge
      completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLSessionAuthChallengeDisposition disposition, NSURLCredential *_Nullable credential))answer;
- (void)URLSession:(NSURLSession *)session
                 task:(NSURLSessionTask *)task
    needNewBodyStream:(void (NS_SWIFT_SENDABLE ^)(NSInputStream *_Nullable stream))answer
    NS_SWIFT_ASYNC_NAME(urlSession(_:needNewBodyStreamForTask:));
- (void)URLSession:(NSURLSession *)session
                           task:(NSURLSessionTask *)task
    needNewBodyStreamFromOffset:(int64_t)offset
              completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSInputStream *_Nullable stream))answer
    NS_SWIFT_NAME(urlSession(_:task:needNewBodyStreamFrom:completionHandler:))
    NS_SWIFT_ASYNC_NAME(urlSession(_:needNewBodyStreamForTask:from:));
- (void)URLSession:(NSURLSession *)session
                        task:(NSURLSessionTask *)task
             didSendBodyData:(int64_t)bytes
              totalBytesSent:(int64_t)sent
    totalBytesExpectedToSend:(int64_t)expected;
/* An answer with a status from 100 to 199. */
- (void)URLSession:(NSURLSession *)session
                               task:(NSURLSessionTask *)task
    didReceiveInformationalResponse:(NSHTTPURLResponse *)response;
- (void)URLSession:(NSURLSession *)session
                          task:(NSURLSessionTask *)task
    didFinishCollectingMetrics:(NSURLSessionTaskMetrics *)metrics;
- (void)URLSession:(NSURLSession *)session task:(NSURLSessionTask *)task didCompleteWithError:(nullable NSError *)error;
@end

/* of data and upload tasks, */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionDataDelegate)
@protocol NSURLSessionDataDelegate <NSURLSessionTaskDelegate>
@optional
- (void)URLSession:(NSURLSession *)session
              dataTask:(NSURLSessionDataTask *)task
    didReceiveResponse:(NSURLResponse *)response
     completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSURLSessionResponseDisposition disposition))answer;
- (void)URLSession:(NSURLSession *)session
                 dataTask:(NSURLSessionDataTask *)task
    didBecomeDownloadTask:(NSURLSessionDownloadTask *)download;
- (void)URLSession:(NSURLSession *)session
               dataTask:(NSURLSessionDataTask *)task
    didBecomeStreamTask:(NSURLSessionStreamTask *)stream;
- (void)URLSession:(NSURLSession *)session dataTask:(NSURLSessionDataTask *)task didReceiveData:(NSData *)data;
- (void)URLSession:(NSURLSession *)session
             dataTask:(NSURLSessionDataTask *)task
    willCacheResponse:(NSCachedURLResponse *)response
    completionHandler:(void (NS_SWIFT_SENDABLE ^)(NSCachedURLResponse *_Nullable response))answer;
@end

/* of downloads, whose file is deleted when the method returns. */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionDownloadDelegate)
@protocol NSURLSessionDownloadDelegate <NSURLSessionTaskDelegate>
- (void)URLSession:(NSURLSession *)session
                 downloadTask:(NSURLSessionDownloadTask *)task
    didFinishDownloadingToURL:(NSURL *)file;
@optional
- (void)URLSession:(NSURLSession *)session
                 downloadTask:(NSURLSessionDownloadTask *)task
                 didWriteData:(int64_t)bytes
            totalBytesWritten:(int64_t)written
    totalBytesExpectedToWrite:(int64_t)expected;
- (void)URLSession:(NSURLSession *)session
          downloadTask:(NSURLSessionDownloadTask *)task
     didResumeAtOffset:(int64_t)offset
    expectedTotalBytes:(int64_t)expected;
@end

/* of streams, */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionStreamDelegate)
@protocol NSURLSessionStreamDelegate <NSURLSessionTaskDelegate>
@optional
- (void)URLSession:(NSURLSession *)session readClosedForStreamTask:(NSURLSessionStreamTask *)task;
- (void)URLSession:(NSURLSession *)session writeClosedForStreamTask:(NSURLSessionStreamTask *)task;
- (void)URLSession:(NSURLSession *)session betterRouteDiscoveredForStreamTask:(NSURLSessionStreamTask *)task;
/* Its -captureStreams is done. */
- (void)URLSession:(NSURLSession *)session
              streamTask:(NSURLSessionStreamTask *)task
    didBecomeInputStream:(NSInputStream *)input
            outputStream:(NSOutputStream *)output;
@end

/* and of web sockets. */
NS_SWIFT_SENDABLE NS_SWIFT_NAME(URLSessionWebSocketDelegate)
@protocol NSURLSessionWebSocketDelegate <NSURLSessionTaskDelegate>
@optional
- (void)URLSession:(NSURLSession *)session
          webSocketTask:(NSURLSessionWebSocketTask *)task
    didOpenWithProtocol:(nullable NSString *)protocol;
- (void)URLSession:(NSURLSession *)session
       webSocketTask:(NSURLSessionWebSocketTask *)task
    didCloseWithCode:(NSURLSessionWebSocketCloseCode)code
              reason:(nullable NSData *)reason;
@end

NS_ASSUME_NONNULL_END

#endif
