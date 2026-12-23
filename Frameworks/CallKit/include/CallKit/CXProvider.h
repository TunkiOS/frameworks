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

/// Why a call has ended, if not by an action.
enum API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) CXCallEndedReason : NSInteger {
    /// Something went wrong.
    CXCallEndedReasonFailed = 1,
    /// The other side hung up.
    CXCallEndedReasonRemoteEnded = 2,
    /// Nobody answered in time.
    CXCallEndedReasonUnanswered = 3,
    /// It was answered on another device.
    CXCallEndedReasonAnsweredElsewhere = 4,
    /// It was declined on another device.
    CXCallEndedReasonDeclinedElsewhere = 5
};

/// Carries out actions. Each must be fulfilled or failed.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@protocol CXProviderDelegate <NSObject>
/// The provider starts over. All calls must be ended.
- (void)providerDidReset:(nonnull CXProvider *)provider;
@optional
/// The provider is ready.
- (void)providerDidBegin:(nonnull CXProvider *)provider;
/// Actions that belong together are to be carried out. If the answer is false, each is given to its method below.
- (BOOL)provider:(nonnull CXProvider *)provider executeTransaction:(nonnull CXTransaction *)transaction;
/// A call is to be made.
- (void)provider:(nonnull CXProvider *)provider performStartCallAction:(nonnull CXStartCallAction *)action;
/// A call is to be answered.
- (void)provider:(nonnull CXProvider *)provider performAnswerCallAction:(nonnull CXAnswerCallAction *)action;
/// A call is to be ended.
- (void)provider:(nonnull CXProvider *)provider performEndCallAction:(nonnull CXEndCallAction *)action;
/// A call is to be put on hold or taken off.
- (void)provider:(nonnull CXProvider *)provider performSetHeldCallAction:(nonnull CXSetHeldCallAction *)action;
/// A call is to be muted or not.
- (void)provider:(nonnull CXProvider *)provider performSetMutedCallAction:(nonnull CXSetMutedCallAction *)action;
/// A call is to be joined with another or to leave it.
- (void)provider:(nonnull CXProvider *)provider performSetGroupCallAction:(nonnull CXSetGroupCallAction *)action;
/// Tones are to be sent.
- (void)provider:(nonnull CXProvider *)provider performPlayDTMFCallAction:(nonnull CXPlayDTMFCallAction *)action;
/// An action wasn't carried out in time.
- (void)provider:(nonnull CXProvider *)provider timedOutPerformingAction:(nonnull CXAction *)action;
/// The sound of the call can start.
- (void)provider:(nonnull CXProvider *)provider didActivateAudioSession:(nonnull AVAudioSession *)audioSession;
/// The sound of the call has to end.
- (void)provider:(nonnull CXProvider *)provider didDeactivateAudioSession:(nonnull AVAudioSession *)audioSession;
@end

/// Tells the system of a program's calls, and the program of what is to be done.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXProvider : NSObject
/// Makes a provider.
- (nonnull instancetype)initWithConfiguration:(nonnull CXProviderConfiguration *)configuration __attribute__((objc_designated_initializer));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Sets what carries out actions, and the queue for that. Without one it is the main queue.
- (void)setDelegate:(nullable id<CXProviderDelegate>)delegate queue:(nullable dispatch_queue_t)queue;
/// A call has come in. The error says why it isn't shown.
- (void)reportNewIncomingCallWithUUID:(nonnull NSUUID *)UUID update:(nonnull CXCallUpdate *)update completion:(nonnull void (^)(NSError * _Nullable))completion;
/// Something about a call is new.
- (void)reportCallWithUUID:(nonnull NSUUID *)UUID updated:(nonnull CXCallUpdate *)update;
/// A call has ended. Without a date it was now.
- (void)reportCallWithUUID:(nonnull NSUUID *)UUID endedAtDate:(nullable NSDate *)dateEnded reason:(CXCallEndedReason)endedReason;
/// A call that was made has started to connect. Without a date it was now.
- (void)reportOutgoingCallWithUUID:(nonnull NSUUID *)UUID startedConnectingAtDate:(nullable NSDate *)dateStartedConnecting;
/// A call that was made is connected. Without a date it was now.
- (void)reportOutgoingCallWithUUID:(nonnull NSUUID *)UUID connectedAtDate:(nullable NSDate *)dateConnected;
/// A notification extension got a call for the program.
+ (void)reportNewIncomingVoIPPushPayload:(nonnull NSDictionary *)dictionaryPayload completion:(nullable void (^)(NSError * _Nullable))completion API_AVAILABLE(ios(14.5), macCatalyst(14.5)) API_UNAVAILABLE(tvos, watchos, macos);
/// What the program's calls can do and look like.
@property (readwrite, copy, nonatomic) CXProviderConfiguration * _Nonnull configuration;
/// Ends the provider and all of its calls.
- (void)invalidate;
/// The actions that weren't carried out yet.
@property (readonly, copy, nonatomic) NSArray<CXTransaction *> * _Nonnull pendingTransactions;
/// The actions of a class for a call that weren't carried out yet.
- (nonnull NSArray<__kindof CXCallAction *> *)pendingCallActionsOfClass:(nonnull Class)callActionClass withCallUUID:(nonnull NSUUID *)callUUID;
@end

#ifdef __cplusplus
}
#endif
