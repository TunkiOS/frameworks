#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@protocol AVAssetResourceLoaderDelegate;
@class AVAssetResourceLoadingRequest;
@class AVAssetResourceRenewalRequest;
@class AVAssetResourceLoaderInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Asks a delegate for the data of addresses that nothing else can load.
API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoader : NSObject {
@private
    AVAssetResourceLoaderInternal *_resourceLoader;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Sets who is asked for data, and the queue for it.
- (void)setDelegate:(nullable id<AVAssetResourceLoaderDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, nonatomic, weak, nullable) id<AVAssetResourceLoaderDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@end

@class NSURLAuthenticationChallenge;

/// Gives the data that an asset loader can't get itself.
@protocol AVAssetResourceLoaderDelegate <NSObject>
@optional
/// Data is needed. YES promises to finish the request, now or later.
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForLoadingOfRequestedResource:(nonnull AVAssetResourceLoadingRequest *)loadingRequest API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Data has to be renewed. YES promises to finish the request.
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForRenewalOfRequestedResource:(nonnull AVAssetResourceRenewalRequest *)renewalRequest API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The data isn't needed any more.
- (void)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader didCancelLoadingRequest:(nonnull AVAssetResourceLoadingRequest *)loadingRequest API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// A server wants to know who asks. YES promises an answer.
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForResponseToAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)authenticationChallenge API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The answer isn't needed any more.
- (void)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader didCancelAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)authenticationChallenge API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetResourceLoadingRequestor;
@class AVAssetResourceLoadingRequestorInternal;

/// Who a request is made for.
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequestor : NSObject {
@private
    AVAssetResourceLoadingRequestorInternal *_requestor;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Whether there are reports about sessions that have ended.
@property (readonly, nonatomic) BOOL providesExpiredSessionReports;
@end

@class AVAssetResourceLoadingRequestInternal;
@class AVAssetResourceLoadingContentInformationRequest;
@class AVAssetResourceLoadingDataRequest;

/// Asks for some data of an address.
API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest : NSObject {
@private
    AVAssetResourceLoadingRequestInternal *_loadingRequest;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The address, with what belongs to it.
@property (readonly, nonatomic) NSURLRequest * _Nonnull request;
/// Whether it was answered.
@property (readonly, getter=isFinished, nonatomic) BOOL finished;
/// Whether it isn't needed any more.
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What has to be filled in about the data as a whole, or nil.
@property (readonly, nonatomic, nullable) AVAssetResourceLoadingContentInformationRequest *contentInformationRequest API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Which bytes are needed, or nil.
@property (readonly, nonatomic, nullable) AVAssetResourceLoadingDataRequest *dataRequest API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// What a server would have answered. Nil at first.
@property (copy, nonatomic, nullable) NSURLResponse *response API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Another address to load from. Nil at first.
@property (copy, nonatomic, nullable) NSURLRequest *redirect API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Who it is made for.
@property (readonly, nonatomic, nonnull) AVAssetResourceLoadingRequestor *requestor API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that everything was given.
- (void)finishLoading API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Says that it failed.
- (void)finishLoadingWithError:(nullable NSError *)error;
@end

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceRenewalRequest : AVAssetResourceLoadingRequest
@end

@class AVAssetResourceLoadingContentInformationRequestInternal;

/// What is known about data as a whole. The delegate fills it in.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingContentInformationRequest : NSObject {
@private
    AVAssetResourceLoadingContentInformationRequestInternal *_contentInformationRequest;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The kind of file, as a type identifier.
@property (copy, nonatomic, nullable) NSString *contentType;
/// The kinds of files that would do, or nil.
@property (readonly, nonatomic, nullable) NSArray<NSString *> *allowedContentTypes API_AVAILABLE(ios(11.2), macos(10.13.2), tvos(11.2), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How many bytes there are in all.
@property (nonatomic) long long contentLength;
/// Whether any part can be asked for.
@property (getter=isByteRangeAccessSupported, nonatomic) BOOL byteRangeAccessSupported;
/// When it has to be asked for again, or nil.
@property (copy, nonatomic, nullable) NSDate *renewalDate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether everything is there at once.
@property (getter=isEntireLengthAvailableOnDemand, nonatomic) BOOL entireLengthAvailableOnDemand API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

@class AVAssetResourceLoadingDataRequestInternal;

/// The bytes that are needed.
API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingDataRequest : NSObject {
@private
    AVAssetResourceLoadingDataRequestInternal *_dataRequest;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The first byte.
@property (readonly, nonatomic) long long requestedOffset;
/// How many bytes.
@property (readonly, nonatomic) NSInteger requestedLength;
/// Whether everything to the end is wanted.
@property (readonly, nonatomic) BOOL requestsAllDataToEndOfResource API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The byte after the last one given.
@property (readonly, nonatomic) long long currentOffset;
/// Gives the next bytes. Can be called many times.
- (void)respondWithData:(nonnull NSData *)data;
@end

/// Loading keys.
API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoader(AVAssetResourceLoaderContentKeySupport)
/// Whether keys are asked for in advance. Kept, but there are no keys here.
@property (nonatomic) BOOL preloadsEligibleContentKeys API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Telling servers about the player.
API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVAssetResourceLoader(AVAssetResourceLoaderCommonMediaClientDataSupport)
/// Whether requests say how the player is doing. Kept, but nothing is sent here.
@property (nonatomic) BOOL sendsCommonMediaClientDataAsHTTPHeaders;
@end

/// Asking for keys.
API_DEPRECATED("No longer supported.", ios(6.0, 18.0), macos(10.9, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest(AVAssetResourceLoadingRequestContentKeyRequestSupport)
/// What to send to a server for a key. Nil with an error, as there are no protected streams here.
- (nullable NSData *)streamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nonnull NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(7.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
/// A key to keep, made from a server's answer. Nil with an error here.
- (nullable NSData *)persistentContentKeyFromKeyVendorResponse:(nonnull NSData *)keyVendorResponse options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@end

/// Whether a key is wanted that can be kept.
extern NSString *const _Nonnull AVAssetResourceLoadingRequestStreamingContentKeyRequestRequiresPersistentKey API_DEPRECATED("No longer supported.", macos(10.14, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);

/// Its older methods.
API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest(AVAssetResourceLoadingRequestDeprecated)
/// Gives everything at once and finishes.
- (void)finishLoadingWithResponse:(nullable NSURLResponse *)response data:(nullable NSData *)data redirect:(nullable NSURLRequest *)redirect API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(6.0, 7.0), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
