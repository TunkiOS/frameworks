#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKPublicProtocols.h>

@class GKVoiceChatService;

#ifdef __cplusplus
extern "C" {
#endif

/// The older voice chat, over the game's own network.
API_DEPRECATED("No longer supported.", ios(3.0, 7.0), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(macos, tvos)
@interface GKVoiceChatService : NSObject
/// The program's service.
+ (GKVoiceChatService *)defaultVoiceChatService;
/// Whether it can be used on this device.
+ (BOOL)isVoIPAllowed;
/// Carries its data.
@property (assign) id<GKVoiceChatClient> client API_DEPRECATED("No longer supported.", ios(3.0, 7.0), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos, tvos);
/// Calls someone.
- (BOOL)startVoiceChatWithParticipantID:(NSString *)participantID error:(NSError * *)error;
/// Ends a call.
- (void)stopVoiceChatWithParticipantID:(NSString *)participantID;
/// Says yes to a call.
- (BOOL)acceptCallID:(NSInteger)callID error:(NSError * *)error;
/// Says no to a call.
- (void)denyCallID:(NSInteger)callID;
/// Takes data that came fast.
- (void)receivedRealTimeData:(NSData *)audio fromParticipantID:(NSString *)participantID;
/// Takes data that came for sure.
- (void)receivedData:(NSData *)arbitraryData fromParticipantID:(NSString *)participantID;
/// Whether the microphone is off.
@property (getter=isMicrophoneMuted, nonatomic) BOOL microphoneMuted;
/// The volume of the other side, from 0 to 1.
@property (nonatomic) float remoteParticipantVolume;
/// Whether to measure how loud the other side is.
@property (getter=isOutputMeteringEnabled, nonatomic) BOOL outputMeteringEnabled;
/// Whether to measure how loud this side is.
@property (getter=isInputMeteringEnabled, nonatomic) BOOL inputMeteringEnabled;
/// How loud the other side is, in decibels.
@property (readonly) float outputMeterLevel;
/// How loud this side is, in decibels.
@property (readonly) float inputMeterLevel;
@end

#ifdef __cplusplus
}
#endif
