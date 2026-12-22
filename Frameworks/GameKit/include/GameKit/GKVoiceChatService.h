#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKDefines.h>
#import <GameKit/GKPublicProtocols.h>

@class GKVoiceChatService;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(3.0, 7.0), visionos(1.0, 1.0), watchos(3.0, 3.0)) API_UNAVAILABLE(macos, tvos)
@interface GKVoiceChatService : NSObject
+ (GKVoiceChatService *)defaultVoiceChatService;
+ (BOOL)isVoIPAllowed;
@property (assign) id<GKVoiceChatClient> client API_DEPRECATED("No longer supported.", ios(3.0, 7.0), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(macos, tvos);
- (BOOL)startVoiceChatWithParticipantID:(NSString *)participantID error:(NSError * *)error;
- (void)stopVoiceChatWithParticipantID:(NSString *)participantID;
- (BOOL)acceptCallID:(NSInteger)callID error:(NSError * *)error;
- (void)denyCallID:(NSInteger)callID;
- (void)receivedRealTimeData:(NSData *)audio fromParticipantID:(NSString *)participantID;
- (void)receivedData:(NSData *)arbitraryData fromParticipantID:(NSString *)participantID;
@property (getter=isMicrophoneMuted, nonatomic) BOOL microphoneMuted;
@property (nonatomic) float remoteParticipantVolume;
@property (getter=isOutputMeteringEnabled, nonatomic) BOOL outputMeteringEnabled;
@property (getter=isInputMeteringEnabled, nonatomic) BOOL inputMeteringEnabled;
@property (readonly) float outputMeterLevel;
@property (readonly) float inputMeterLevel;
@end

#ifdef __cplusplus
}
#endif
