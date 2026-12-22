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

API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoader : NSObject {
@private
    AVAssetResourceLoaderInternal *_resourceLoader;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (void)setDelegate:(nullable id<AVAssetResourceLoaderDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
@property (readonly, nonatomic, weak, nullable) id<AVAssetResourceLoaderDelegate> delegate;
@property (readonly, nonatomic, nullable) dispatch_queue_t delegateQueue;
@end

@class NSURLAuthenticationChallenge;

@protocol AVAssetResourceLoaderDelegate <NSObject>
@optional
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForLoadingOfRequestedResource:(nonnull AVAssetResourceLoadingRequest *)loadingRequest API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForRenewalOfRequestedResource:(nonnull AVAssetResourceRenewalRequest *)renewalRequest API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader didCancelLoadingRequest:(nonnull AVAssetResourceLoadingRequest *)loadingRequest API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (BOOL)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader shouldWaitForResponseToAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)authenticationChallenge API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)resourceLoader:(nonnull AVAssetResourceLoader *)resourceLoader didCancelAuthenticationChallenge:(nonnull NSURLAuthenticationChallenge *)authenticationChallenge API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetResourceLoadingRequestor;
@class AVAssetResourceLoadingRequestorInternal;

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequestor : NSObject {
@private
    AVAssetResourceLoadingRequestorInternal *_requestor;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) BOOL providesExpiredSessionReports;
@end

@class AVAssetResourceLoadingRequestInternal;
@class AVAssetResourceLoadingContentInformationRequest;
@class AVAssetResourceLoadingDataRequest;

API_AVAILABLE(macos(10.9), ios(6.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest : NSObject {
@private
    AVAssetResourceLoadingRequestInternal *_loadingRequest;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSURLRequest * _Nonnull request;
@property (readonly, getter=isFinished, nonatomic) BOOL finished;
@property (readonly, getter=isCancelled, nonatomic) BOOL cancelled API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) AVAssetResourceLoadingContentInformationRequest *contentInformationRequest API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic, nullable) AVAssetResourceLoadingDataRequest *dataRequest API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSURLResponse *response API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (copy, nonatomic, nullable) NSURLRequest *redirect API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) AVAssetResourceLoadingRequestor *requestor API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)finishLoading API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
- (void)finishLoadingWithError:(nullable NSError *)error;
@end

API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceRenewalRequest : AVAssetResourceLoadingRequest
@end

@class AVAssetResourceLoadingContentInformationRequestInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingContentInformationRequest : NSObject {
@private
    AVAssetResourceLoadingContentInformationRequestInternal *_contentInformationRequest;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (copy, nonatomic, nullable) NSString *contentType;
@property (readonly, nonatomic, nullable) NSArray<NSString *> *allowedContentTypes API_AVAILABLE(ios(11.2), macos(10.13.2), tvos(11.2), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) long long contentLength;
@property (getter=isByteRangeAccessSupported, nonatomic) BOOL byteRangeAccessSupported;
@property (copy, nonatomic, nullable) NSDate *renewalDate API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (getter=isEntireLengthAvailableOnDemand, nonatomic) BOOL entireLengthAvailableOnDemand API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

@class AVAssetResourceLoadingDataRequestInternal;

API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingDataRequest : NSObject {
@private
    AVAssetResourceLoadingDataRequestInternal *_dataRequest;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) long long requestedOffset;
@property (readonly, nonatomic) NSInteger requestedLength;
@property (readonly, nonatomic) BOOL requestsAllDataToEndOfResource API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) long long currentOffset;
- (void)respondWithData:(nonnull NSData *)data;
@end

API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoader(AVAssetResourceLoaderContentKeySupport)
@property (nonatomic) BOOL preloadsEligibleContentKeys API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0), visionos(2.0))
@interface AVAssetResourceLoader(AVAssetResourceLoaderCommonMediaClientDataSupport)
@property (nonatomic) BOOL sendsCommonMediaClientDataAsHTTPHeaders;
@end

API_DEPRECATED("No longer supported.", ios(6.0, 18.0), macos(10.9, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest(AVAssetResourceLoadingRequestContentKeyRequestSupport)
- (nullable NSData *)streamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nonnull NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(7.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
- (nullable NSData *)persistentContentKeyFromKeyVendorResponse:(nonnull NSData *)keyVendorResponse options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.15, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);
@end

extern NSString *const _Nonnull AVAssetResourceLoadingRequestStreamingContentKeyRequestRequiresPersistentKey API_DEPRECATED("No longer supported.", macos(10.14, 15.0), ios(9.0, 18.0), tvos(9.0, 18.0)) API_UNAVAILABLE(watchos, visionos);

API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetResourceLoadingRequest(AVAssetResourceLoadingRequestDeprecated)
- (void)finishLoadingWithResponse:(nullable NSURLResponse *)response data:(nullable NSData *)data redirect:(nullable NSURLRequest *)redirect API_DEPRECATED("No longer supported.", macos(10.15, 10.15), ios(6.0, 7.0), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
