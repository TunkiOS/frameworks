#pragma once
#include <os/availability.h>
#import <Foundation/NSObjCRuntime.h>
#import <CoreHaptics/CHHapticEvent.h>
#import <CoreHaptics/CHHapticPatternPlayer.h>

@class CHHapticPattern;
@class AVAudioSession;
@protocol CHHapticDeviceCapability;
@class CASpatialAudioExperience;
typedef void (^CHHapticCompletionHandler)(NSError * _Nullable);

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CHHapticEngineFinishedAction : NSInteger;
typedef enum CHHapticEngineFinishedAction CHHapticEngineFinishedAction;

enum CHHapticEngineFinishedAction : NSInteger {
    CHHapticEngineFinishedActionStopEngine = 1,
    CHHapticEngineFinishedActionLeaveEngineRunning = 2
};
typedef CHHapticEngineFinishedAction (^CHHapticEngineFinishedHandler)(NSError * _Nullable) __attribute__((swift_bridged_typedef));
enum __attribute__((enum_extensibility(open))) CHHapticEngineStoppedReason : NSInteger;
typedef enum CHHapticEngineStoppedReason CHHapticEngineStoppedReason;

enum CHHapticEngineStoppedReason : NSInteger {
    CHHapticEngineStoppedReasonAudioSessionInterrupt = 1,
    CHHapticEngineStoppedReasonApplicationSuspended = 2,
    CHHapticEngineStoppedReasonIdleTimeout = 3,
    CHHapticEngineStoppedReasonNotifyWhenFinished = 4,
    CHHapticEngineStoppedReasonEngineDestroyed = 5,
    CHHapticEngineStoppedReasonGameControllerDisconnect = 6,
    CHHapticEngineStoppedReasonSystemError = -1
};
typedef void (^CHHapticEngineStoppedHandler)(CHHapticEngineStoppedReason);
typedef void (^CHHapticEngineResetHandler)(void);
@class CHHapticEngine;
typedef NSString *CHHapticAudioResourceKey;
__attribute__((visibility("default"))) extern CHHapticAudioResourceKey CHHapticAudioResourceKeyUseVolumeEnvelope API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), macCatalyst(15.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern CHHapticAudioResourceKey CHHapticAudioResourceKeyLoopEnabled API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), macCatalyst(16.0)) API_UNAVAILABLE(watchos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(13.0), macos(10.15), tvos(14.0), macCatalyst(13.0)) API_UNAVAILABLE(watchos)
@interface CHHapticEngine : NSObject
+ (nonnull id<CHHapticDeviceCapability>)capabilitiesForHardware;
@property (readonly) NSTimeInterval currentTime;
@property (readwrite, atomic) CHHapticEngineStoppedHandler _Nonnull stoppedHandler;
@property (readwrite, atomic) CHHapticEngineResetHandler _Nonnull resetHandler;
@property (readwrite, nonatomic) BOOL playsHapticsOnly;
@property (readwrite, nonatomic) BOOL playsAudioOnly API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), tvos(16.0)) API_UNAVAILABLE(watchos);
@property (readwrite, nonatomic) BOOL isMutedForAudio;
@property (readwrite, nonatomic) BOOL isMutedForHaptics;
@property (getter=isAutoShutdownEnabled, nonatomic) BOOL autoShutdownEnabled;
- (nullable instancetype)init __attribute__((unavailable));
- (nullable instancetype)initAndReturnError:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithAudioSession:(nullable AVAudioSession *)audioSession error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (void)startWithCompletionHandler:(CHHapticCompletionHandler _Nullable)completionHandler;
- (BOOL)startAndReturnError:(NSError * _Nullable * _Nullable)outError;
- (void)stopWithCompletionHandler:(CHHapticCompletionHandler _Nullable)completionHandler;
- (void)notifyWhenPlayersFinished:(nonnull CHHapticEngineFinishedHandler)finishedHandler;
- (nullable id<CHHapticPatternPlayer>)createPlayerWithPattern:(nonnull CHHapticPattern *)pattern error:(NSError * _Nullable * _Nullable)outError;
- (nullable id<CHHapticAdvancedPatternPlayer>)createAdvancedPlayerWithPattern:(nonnull CHHapticPattern *)pattern error:(NSError * _Nullable * _Nullable)outError;
- (CHHapticAudioResourceID)registerAudioResource:(nonnull NSURL *)resourceURL options:(nonnull NSDictionary *)options error:(NSError * _Nullable * _Nullable)outError __attribute__((swift_error(zero_result)));
- (BOOL)unregisterAudioResource:(CHHapticAudioResourceID)resourceID error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)playPatternFromURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)playPatternFromData:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)outError;
@property (copy, nonnull) CASpatialAudioExperience *intendedSpatialExperience __attribute__((swift_private)) API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(ios, macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
