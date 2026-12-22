#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKPublicConstants.h>

@class GKSession;
@protocol GKSessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@protocol GKSessionDelegate <NSObject>
@optional
- (void)session:(nonnull GKSession *)session peer:(nonnull NSString *)peerID didChangeState:(GKPeerConnectionState)state;
- (void)session:(nonnull GKSession *)session didReceiveConnectionRequestFromPeer:(nonnull NSString *)peerID;
- (void)session:(nonnull GKSession *)session connectionWithPeerFailed:(nonnull NSString *)peerID withError:(nonnull NSError *)error;
- (void)session:(nonnull GKSession *)session didFailWithError:(nonnull NSError *)error;
@end

@class GKVoiceChatService;

API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.6, 10.8), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos)
@protocol GKVoiceChatClient <NSObject>
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService sendData:(nonnull NSData *)data toParticipantID:(nonnull NSString *)participantID;
- (nonnull NSString *)participantID;
@optional
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService sendRealTimeData:(nonnull NSData *)data toParticipantID:(nonnull NSString *)participantID;
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didStartWithParticipantID:(nonnull NSString *)participantID;
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didNotStartWithParticipantID:(nonnull NSString *)participantID error:(nullable NSError *)error;
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didStopWithParticipantID:(nonnull NSString *)participantID error:(nullable NSError *)error;
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didReceiveInvitationFromParticipantID:(nonnull NSString *)participantID callID:(NSInteger)callID;
@end

#ifdef __cplusplus
}
#endif
