#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVContentKeySessionInternal;
@class AVContentKeyRequest;
@class AVContentKeyResponse;
@class AVPersistableContentKeyRequest;
@protocol AVContentKeyRecipient;
@protocol AVContentKeySessionDelegate;
@class AVContentKeySpecifier;
@class AVContentKey;
/// How keys are exchanged.
typedef NSString *AVContentKeySystem __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

/// Keys are exchanged in this way: fair play streaming.
extern const AVContentKeySystem _Nonnull AVContentKeySystemFairPlayStreaming API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));
/// Keys are exchanged in this way: clear key.
extern const AVContentKeySystem _Nonnull AVContentKeySystemClearKey API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(7.0), visionos(1.0));
/// Keys are exchanged in this way: authorization token.
extern const AVContentKeySystem _Nonnull AVContentKeySystemAuthorizationToken API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(7.0), visionos(1.0));
@class AVContentKeySession;
/// What a server's context for playing depends on.
typedef NSString *AVContentKeySessionServerPlaybackContextOption __attribute__((swift_wrapper(enum)));
/// The option for this: protocol versions.
extern const AVContentKeySessionServerPlaybackContextOption _Nonnull AVContentKeySessionServerPlaybackContextOptionProtocolVersions API_AVAILABLE(macos(10.15), ios(12.2), tvos(17.0), watchos(7.0), visionos(1.0));
/// The option for this: server challenge.
extern const AVContentKeySessionServerPlaybackContextOption _Nonnull AVContentKeySessionServerPlaybackContextOptionServerChallenge API_AVAILABLE(macos(10.15), ios(12.2), tvos(17.0), watchos(7.0), visionos(1.0));

API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0))
@interface AVContentKeySession : NSObject {
@private
    AVContentKeySessionInternal *_session;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull instancetype)contentKeySessionWithKeySystem:(nonnull AVContentKeySystem)keySystem API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(7.0), visionos(1.0));
+ (nonnull instancetype)contentKeySessionWithKeySystem:(nonnull AVContentKeySystem)keySystem storageDirectoryAtURL:(nonnull NSURL *)storageURL;
/// Sets who is asked and told, and the queue for it.
- (void)setDelegate:(nullable id<AVContentKeySessionDelegate>)delegate queue:(nullable dispatch_queue_t)delegateQueue;
/// Who is asked and told. Not kept alive.
@property (readonly, weak, nullable) id<AVContentKeySessionDelegate> delegate;
/// The queue the delegate is called on.
@property (readonly, nullable) dispatch_queue_t delegateQueue;
@property (readonly, nullable) NSURL *storageURL;
@property (readonly) AVContentKeySystem _Nonnull keySystem;
@property (readwrite) BOOL supportsAdvisoryKeys API_AVAILABLE(ios(27.0), tvos(27.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
- (void)expire;
@property (readonly, nullable) NSData *contentProtectionSessionIdentifier;
- (void)processContentKeyRequestWithIdentifier:(nullable id)identifier initializationData:(nullable NSData *)initializationData options:(nullable NSDictionary<NSString *,id> *)options;
- (void)renewExpiringResponseDataForContentKeyRequest:(nonnull AVContentKeyRequest *)contentKeyRequest;
- (void)makeSecureTokenForExpirationDateOfPersistableContentKey:(nonnull NSData *)persistableContentKeyData completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(11.0), tvos(17.0), watchos(7.0), visionos(1.0));
- (void)invalidatePersistableContentKey:(nonnull NSData *)persistableContentKeyData options:(nullable NSDictionary<AVContentKeySessionServerPlaybackContextOption,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(12.2), tvos(17.0), watchos(7.0), visionos(1.0));
- (void)invalidateAllPersistableContentKeysForApp:(nonnull NSData *)appIdentifier options:(nullable NSDictionary<AVContentKeySessionServerPlaybackContextOption,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler API_AVAILABLE(macos(10.15), ios(12.2), tvos(17.0), watchos(7.0), visionos(1.0));
@end

@interface AVContentKeySession(AVContentKeyRecipients)
- (void)addContentKeyRecipient:(nonnull id<AVContentKeyRecipient>)recipient;
- (void)removeContentKeyRecipient:(nonnull id<AVContentKeyRecipient>)recipient;
@property (readonly) NSArray<id<AVContentKeyRecipient>> * _Nonnull contentKeyRecipients;
@end

@interface AVContentKeySession(AVContentKeySessionPendingExpiredSessionReports)
+ (nonnull NSArray<NSData *> *)pendingExpiredSessionReportsWithAppIdentifier:(nonnull NSData *)appIdentifier storageDirectoryAtURL:(nonnull NSURL *)storageURL;
+ (void)removePendingExpiredSessionReports:(nonnull NSArray<NSData *> *)expiredSessionReports withAppIdentifier:(nonnull NSData *)appIdentifier storageDirectoryAtURL:(nonnull NSURL *)storageURL;
@end

/// Why a key is asked for again.
typedef NSString *AVContentKeyRequestRetryReason __attribute__((swift_wrapper(enum))) API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));
/// Asked again for this reason: timed out.
extern const AVContentKeyRequestRetryReason _Nonnull AVContentKeyRequestRetryReasonTimedOut API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));
/// Asked again for this reason: received response with expired lease.
extern const AVContentKeyRequestRetryReason _Nonnull AVContentKeyRequestRetryReasonReceivedResponseWithExpiredLease API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));
/// Asked again for this reason: received obsolete content key.
extern const AVContentKeyRequestRetryReason _Nonnull AVContentKeyRequestRetryReasonReceivedObsoleteContentKey API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));

API_AVAILABLE(ios(10.3), macos(10.12.4), tvos(10.2), watchos(7.0), visionos(1.0))
@protocol AVContentKeySessionDelegate <NSObject>
- (void)contentKeySession:(nonnull AVContentKeySession *)session didProvideContentKeyRequest:(nonnull AVContentKeyRequest *)keyRequest;
@optional
- (void)contentKeySession:(nonnull AVContentKeySession *)session didProvideRenewingContentKeyRequest:(nonnull AVContentKeyRequest *)keyRequest;
- (void)contentKeySession:(nonnull AVContentKeySession *)session didProvidePersistableContentKeyRequest:(nonnull AVPersistableContentKeyRequest *)keyRequest;
- (void)contentKeySession:(nonnull AVContentKeySession *)session didUpdatePersistableContentKey:(nonnull NSData *)persistableContentKey forContentKeyIdentifier:(nonnull id)keyIdentifier API_AVAILABLE(macos(10.15), ios(11.0), tvos(17.0), watchos(7.0), visionos(1.0));
- (void)contentKeySession:(nonnull AVContentKeySession *)session contentKeyRequest:(nonnull AVContentKeyRequest *)keyRequest didFailWithError:(nonnull NSError *)err;
- (BOOL)contentKeySession:(nonnull AVContentKeySession *)session shouldRetryContentKeyRequest:(nonnull AVContentKeyRequest *)keyRequest reason:(nonnull AVContentKeyRequestRetryReason)retryReason;
- (void)contentKeySession:(nonnull AVContentKeySession *)session contentKeyRequestDidSucceed:(nonnull AVContentKeyRequest *)keyRequest API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(7.0), visionos(1.0));
- (void)contentKeySessionContentProtectionSessionIdentifierDidChange:(nonnull AVContentKeySession *)session;
- (void)contentKeySessionDidGenerateExpiredSessionReport:(nonnull AVContentKeySession *)session API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(7.0), visionos(1.0));
- (void)contentKeySession:(nonnull AVContentKeySession *)session externalProtectionStatusDidChangeForContentKey:(nonnull AVContentKey *)contentKey API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
- (void)contentKeySession:(nonnull AVContentKeySession *)session didProvideContentKeyRequests:(nonnull NSArray<AVContentKeyRequest *> *)keyRequests forInitializationData:(nullable NSData *)initializationData API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), watchos(10.4), visionos(1.1));
@end

enum __attribute__((enum_extensibility(open))) AVContentKeyRequestStatus : NSInteger;
typedef enum AVContentKeyRequestStatus AVContentKeyRequestStatus;

enum API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0)) AVContentKeyRequestStatus : NSInteger {
    AVContentKeyRequestStatusRequestingResponse = 0,
    AVContentKeyRequestStatusReceivedResponse = 1,
    AVContentKeyRequestStatusRenewed = 2,
    AVContentKeyRequestStatusRetried = 3,
    AVContentKeyRequestStatusCancelled = 4,
    AVContentKeyRequestStatusFailed = 5
};
@class AVContentKeyRequestInternal;
/// The option of a request for a key: requires validation data in secure token.
extern NSString *const _Nonnull AVContentKeyRequestRequiresValidationDataInSecureTokenKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));

API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0))
@interface AVContentKeyRequest : NSObject {
@private
    AVContentKeyRequestInternal *_contentKeyRequest;
}
/// How far it is.
@property (readonly) AVContentKeyRequestStatus status;
/// Why it failed. Nil unless the status says that it did.
@property (readonly, nullable) NSError *error;
@property (readonly, nullable) id identifier;
@property (readonly, nonatomic, nullable) NSData *initializationData;
@property (readonly, copy) NSDictionary<NSString *,id> * _Nonnull options API_AVAILABLE(ios(12.2), macos(10.14.4), tvos(12.2), watchos(7.0), visionos(1.0));
@property (readonly) BOOL canProvidePersistableContentKey;
@property (readonly) AVContentKeySpecifier * _Nonnull contentKeySpecifier API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@property (readonly, nullable) AVContentKey *contentKey API_AVAILABLE(ios(14.5), macos(11.3), tvos(14.5), watchos(7.4), visionos(1.0));
@property (readonly, weak, nullable) id<AVContentKeyRecipient> originatingRecipient API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
@property (readonly) BOOL canBeFulfilledWithAdvisoryKey API_AVAILABLE(ios(27.0), tvos(27.0)) API_UNAVAILABLE(macCatalyst, macos, watchos, visionos);
- (void)makeStreamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nullable NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))handler;
- (void)makeOptionalStreamingContentKeyRequestDataForApp:(nonnull NSData *)appIdentifier contentIdentifier:(nullable NSData *)contentIdentifier options:(nullable NSDictionary<NSString *,id> *)options completionHandler:(nonnull void (^)(NSData * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(ios(27.0), tvos(27.0)) API_UNAVAILABLE(macos, watchos, visionos, macCatalyst);
- (void)processContentKeyResponse:(nonnull AVContentKeyResponse *)keyResponse;
- (void)processContentKeyResponseError:(nonnull NSError *)error;
- (void)respondByRequestingPersistableContentKeyRequest API_DEPRECATED("No longer supported.", ios(10.3, 11.2)) API_UNAVAILABLE(macos, tvos, watchos, visionos);
- (BOOL)respondByRequestingPersistableContentKeyRequestAndReturnError:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.15), ios(11.2), tvos(17.0), watchos(7.0), visionos(1.0));
@end

API_AVAILABLE(macos(10.15), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0))
@interface AVPersistableContentKeyRequest : AVContentKeyRequest
- (nullable NSData *)persistableContentKeyFromKeyVendorResponse:(nonnull NSData *)keyVendorResponse options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError;
@end

@interface AVContentKeyRequest(AVContentKeyRequestRenewal)
@property (readonly) BOOL renewsExpiringResponseData;
@end

@class AVContentKeyResponseInternal;

API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0))
@interface AVContentKeyResponse : NSObject {
@private
    AVContentKeyResponseInternal *_keyResponse;
}
+ (nonnull instancetype)contentKeyResponseWithFairPlayStreamingKeyResponseData:(nonnull NSData *)keyResponseData;
+ (nonnull instancetype)contentKeyResponseWithClearKeyData:(nonnull NSData *)keyData initializationVector:(nullable NSData *)initializationVector API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0), watchos(7.0), visionos(1.0));
+ (nonnull instancetype)contentKeyResponseWithAuthorizationTokenData:(nonnull NSData *)authorizationTokenData API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(7.0), visionos(1.0));
@end

/// The option of a request for a key: protocol versions.
extern NSString *const _Nonnull AVContentKeyRequestProtocolVersionsKey API_AVAILABLE(macos(10.12.4), ios(10.3), tvos(10.2), watchos(7.0), visionos(1.0));
/// The option of a request for a key: should randomize device identifier.
extern NSString *const _Nonnull AVContentKeyRequestShouldRandomizeDeviceIdentifierKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// The option of a request for a key: random device identifier seed.
extern NSString *const _Nonnull AVContentKeyRequestRandomDeviceIdentifierSeedKey API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

API_AVAILABLE(ios(10.3), macos(10.12.4), tvos(10.2), watchos(7.0), visionos(1.0))
@protocol AVContentKeyRecipient
@optional
- (void)contentKeySession:(nonnull AVContentKeySession *)contentKeySession didProvideContentKey:(nonnull AVContentKey *)contentKey API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));
@required
@property (readonly, nonatomic) BOOL mayRequireContentKeysForMediaDataProcessing;
@end

API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0))
@interface AVContentKeySpecifier : NSObject
+ (nonnull instancetype)contentKeySpecifierForKeySystem:(nonnull AVContentKeySystem)keySystem identifier:(nonnull id)contentKeyIdentifier options:(nonnull NSDictionary<NSString *,id> *)options;
- (nonnull instancetype)initForKeySystem:(nonnull AVContentKeySystem)keySystem identifier:(nonnull id)contentKeyIdentifier options:(nonnull NSDictionary<NSString *,id> *)options;
@property (readonly) AVContentKeySystem _Nonnull keySystem;
@property (readonly) id _Nonnull identifier;
@property (readonly) NSDictionary<NSString *,id> * _Nonnull options;
@end

enum __attribute__((enum_extensibility(open))) AVExternalContentProtectionStatus : NSInteger;
typedef enum AVExternalContentProtectionStatus AVExternalContentProtectionStatus;

enum API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos) AVExternalContentProtectionStatus : NSInteger {
    AVExternalContentProtectionStatusPending = 0,
    AVExternalContentProtectionStatusSufficient = 1,
    AVExternalContentProtectionStatusInsufficient = 2
};

API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0))
@interface AVContentKey : NSObject
@property (readonly) AVContentKeySpecifier * _Nonnull contentKeySpecifier;
@property (readonly) AVExternalContentProtectionStatus externalContentProtectionStatus API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), visionos(1.1)) API_UNAVAILABLE(watchos);
- (void)revoke API_AVAILABLE(macos(14.4), ios(17.4), tvos(17.4), watchos(10.4), visionos(1.1));
@end

/// Attaches a key to a sample.
extern BOOL AVSampleBufferAttachContentKey(CMSampleBufferRef _Nonnull sbuf, AVContentKey * _Nonnull contentKey, NSError * _Nullable * _Nullable outError) API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5), watchos(7.4), visionos(1.0));

#ifdef __cplusplus
}
#endif
