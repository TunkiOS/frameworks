#pragma once
#include <os/availability.h>
#import <AVFAudio/AVAudioTime.h>
#import <PHASE/PHASETypes.h>

@class PHASESoundEventNodeAsset;
@class PHASEEngine;
@class PHASEListener;
@class PHASEMixer;
@class PHASESource;
@class PHASEMixerParameters;
@class PHASESoundEventNodeDefinition;
@class PHASEMetaParameter;
@class PHASEPushStreamNode;
@class PHASEPullStreamNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASESoundEvent : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable instancetype)initWithEngine:(nonnull PHASEEngine *)engine assetIdentifier:(nonnull NSString *)assetIdentifier mixerParameters:(nonnull PHASEMixerParameters *)mixerParameters error:(NSError * _Nullable * _Nullable)error;
- (nullable instancetype)initWithEngine:(nonnull PHASEEngine *)engine assetIdentifier:(nonnull NSString *)assetIdentifier error:(NSError * _Nullable * _Nullable)error;
- (void)prepareWithCompletion:(void (^ _Nullable)(PHASESoundEventPrepareHandlerReason))handler;
- (void)startWithCompletion:(void (^ _Nullable)(PHASESoundEventStartHandlerReason))handler;
- (void)startAtTime:(nullable AVAudioTime *)when completion:(void (^ _Nullable)(PHASESoundEventStartHandlerReason))handler API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
- (void)seekToTime:(double)time completion:(nullable void (^)(PHASESoundEventSeekHandlerReason))handler __attribute__((swift_name("seek(to:completion:)")));
- (void)seekToTime:(double)time resumeAtEngineTime:(nonnull AVAudioTime *)engineTime completion:(nullable void (^)(PHASESoundEventSeekHandlerReason))handler API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("seek(to:resumeAt:completion:)")));
- (void)pause;
- (void)resume;
- (void)resumeAtTime:(nullable AVAudioTime *)time API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("resume(at:)")));
- (void)stopAndInvalidate;
@property (readonly) PHASERenderingState renderingState;
@property (readonly) PHASESoundEventPrepareState prepareState;
@property (readonly, copy) NSDictionary<NSString *,PHASEMetaParameter *> * _Nonnull metaParameters;
@property (readonly, copy) NSDictionary<NSString *,PHASEMixer *> * _Nonnull mixers;
@property (readonly, copy) NSDictionary<NSString *,PHASEPushStreamNode *> * _Nonnull pushStreamNodes;
@property (readonly, copy) NSDictionary<NSString *,PHASEPullStreamNode *> *pullStreamNodes API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isIndefinite) BOOL indefinite;
@end

#ifdef __cplusplus
}
#endif
