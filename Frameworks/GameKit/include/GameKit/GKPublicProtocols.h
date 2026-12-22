#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameKit/GKPublicConstants.h>

@class GKSession;
@protocol GKSessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

/// Follows a session nearby.
API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos)
@protocol GKSessionDelegate <NSObject>
@optional
/// A device is there, or no longer is.
- (void)session:(nonnull GKSession *)session peer:(nonnull NSString *)peerID didChangeState:(GKPeerConnectionState)state;
/// A device wants to connect.
- (void)session:(nonnull GKSession *)session didReceiveConnectionRequestFromPeer:(nonnull NSString *)peerID;
/// A device can't be connected to.
- (void)session:(nonnull GKSession *)session connectionWithPeerFailed:(nonnull NSString *)peerID withError:(nonnull NSError *)error;
/// Something is wrong with the session.
- (void)session:(nonnull GKSession *)session didFailWithError:(nonnull NSError *)error;
@end

@class GKVoiceChatService;

/// Carries the older voice chat over the game's own network.
API_DEPRECATED("No longer supported.", ios(3.0, 7.0), macos(10.6, 10.8), watchos(3.0, 3.0), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos)
@protocol GKVoiceChatClient <NSObject>
/// Send this to someone. It has to arrive.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService sendData:(nonnull NSData *)data toParticipantID:(nonnull NSString *)participantID;
/// What tells the player from others.
- (nonnull NSString *)participantID;
@optional
/// Send this to someone fast. It can be lost.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService sendRealTimeData:(nonnull NSData *)data toParticipantID:(nonnull NSString *)participantID;
/// A call has started.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didStartWithParticipantID:(nonnull NSString *)participantID;
/// A call couldn't start.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didNotStartWithParticipantID:(nonnull NSString *)participantID error:(nullable NSError *)error;
/// A call has ended.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didStopWithParticipantID:(nonnull NSString *)participantID error:(nullable NSError *)error;
/// Someone is calling.
- (void)voiceChatService:(nonnull GKVoiceChatService *)voiceChatService didReceiveInvitationFromParticipantID:(nonnull NSString *)participantID callID:(NSInteger)callID;
@end

#ifdef __cplusplus
}
#endif
