#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKVoiceChatPlayerState : NSInteger;
typedef enum GKVoiceChatPlayerState GKVoiceChatPlayerState;

/// What someone in a voice chat does.
enum API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) GKVoiceChatPlayerState : NSInteger {
    /// They have come.
    GKVoiceChatPlayerConnected,
    /// They have left.
    GKVoiceChatPlayerDisconnected,
    /// They speak.
    GKVoiceChatPlayerSpeaking,
    /// They no longer speak.
    GKVoiceChatPlayerSilent,
    /// They are about to come.
    GKVoiceChatPlayerConnecting
};
@class GKPlayer;

/// Lets the players of a match talk.
API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface GKVoiceChat : NSObject
/// Joins it.
- (void)start;
/// Leaves it.
- (void)stop;
/// Hears someone no longer, or again.
- (void)setPlayer:(nonnull GKPlayer *)player muted:(BOOL)isMuted API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Called when someone does something.
@property (copy, atomic) void (^playerVoiceChatStateDidChangeHandler)(GKPlayer * _Nonnull __strong, GKVoiceChatPlayerState) API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Its name.
@property (readonly, copy, atomic) NSString * _Nonnull name;
/// Whether the microphone is on.
@property (getter=isActive, assign, atomic) BOOL active;
/// The volume, from 0 to 1.
@property (assign, atomic) float volume;
/// Who is in it.
@property (readonly, atomic) NSArray<GKPlayer *> *players API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
/// Whether it can be used on this device.
+ (BOOL)isVoIPAllowed;
@end

/// Older ways.
@interface GKVoiceChat(Deprecated)
/// Called when someone does something, by their identifier.
@property (copy, atomic) void (^ _Nonnull playerStateUpdateHandler)(NSString * _Nonnull __strong, GKVoiceChatPlayerState) API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

/// Ways that are gone.
@interface GKVoiceChat(Obsoleted)
/// What tells players from others, the older way.
@property (readonly, atomic, nullable) NSArray<NSString *> *playerIDs API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
/// Hears someone no longer, or again, by their identifier.
- (void)setMute:(BOOL)isMuted forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
