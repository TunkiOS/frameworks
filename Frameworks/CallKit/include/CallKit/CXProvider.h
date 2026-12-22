#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXAction;
@class CXCallAction;
@class CXCallUpdate;
@class CXProvider;
@class CXProviderConfiguration;
@class CXTransaction;
@class CXStartCallAction;
@class CXAnswerCallAction;
@class CXEndCallAction;
@class CXSetHeldCallAction;
@class CXSetMutedCallAction;
@class CXSetGroupCallAction;
@class CXPlayDTMFCallAction;
@class AVAudioSession;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CXCallEndedReason : NSInteger;
typedef enum CXCallEndedReason CXCallEndedReason;

enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXCallEndedReason : NSInteger {
    CXCallEndedReasonFailed = 1,
    CXCallEndedReasonRemoteEnded = 2,
    CXCallEndedReasonUnanswered = 3,
    CXCallEndedReasonAnsweredElsewhere = 4,
    CXCallEndedReasonDeclinedElsewhere = 5
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@protocol CXProviderDelegate <NSObject>
- (void)providerDidReset:(nonnull CXProvider *)provider;
@optional
- (void)providerDidBegin:(nonnull CXProvider *)provider;
- (BOOL)provider:(nonnull CXProvider *)provider executeTransaction:(nonnull CXTransaction *)transaction;
- (void)provider:(nonnull CXProvider *)provider performStartCallAction:(nonnull CXStartCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performAnswerCallAction:(nonnull CXAnswerCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performEndCallAction:(nonnull CXEndCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performSetHeldCallAction:(nonnull CXSetHeldCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performSetMutedCallAction:(nonnull CXSetMutedCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performSetGroupCallAction:(nonnull CXSetGroupCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider performPlayDTMFCallAction:(nonnull CXPlayDTMFCallAction *)action;
- (void)provider:(nonnull CXProvider *)provider timedOutPerformingAction:(nonnull CXAction *)action;
- (void)provider:(nonnull CXProvider *)provider didActivateAudioSession:(nonnull AVAudioSession *)audioSession;
- (void)provider:(nonnull CXProvider *)provider didDeactivateAudioSession:(nonnull AVAudioSession *)audioSession;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXProvider : NSObject
- (nonnull instancetype)initWithConfiguration:(nonnull CXProviderConfiguration *)configuration __attribute__((objc_designated_initializer));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (void)setDelegate:(nullable id<CXProviderDelegate>)delegate queue:(nullable dispatch_queue_t)queue;
- (void)reportNewIncomingCallWithUUID:(nonnull NSUUID *)UUID update:(nonnull CXCallUpdate *)update completion:(nonnull void (^)(NSError * _Nullable))completion;
- (void)reportCallWithUUID:(nonnull NSUUID *)UUID updated:(nonnull CXCallUpdate *)update;
- (void)reportCallWithUUID:(nonnull NSUUID *)UUID endedAtDate:(nullable NSDate *)dateEnded reason:(CXCallEndedReason)endedReason;
- (void)reportOutgoingCallWithUUID:(nonnull NSUUID *)UUID startedConnectingAtDate:(nullable NSDate *)dateStartedConnecting;
- (void)reportOutgoingCallWithUUID:(nonnull NSUUID *)UUID connectedAtDate:(nullable NSDate *)dateConnected;
+ (void)reportNewIncomingVoIPPushPayload:(nonnull NSDictionary *)dictionaryPayload completion:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(14.5), macCatalyst(14.5)) API_UNAVAILABLE(tvos, watchos, macos);
@property (readwrite, copy, nonatomic) CXProviderConfiguration * _Nonnull configuration;
- (void)invalidate;
@property (readonly, copy, nonatomic) NSArray<CXTransaction *> * _Nonnull pendingTransactions;
- (nonnull NSArray<__kindof CXCallAction *> *)pendingCallActionsOfClass:(nonnull Class)callActionClass withCallUUID:(nonnull NSUUID *)callUUID;
@end

#ifdef __cplusplus
}
#endif
