#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GKVoiceChatPlayerState : NSInteger;
typedef enum GKVoiceChatPlayerState GKVoiceChatPlayerState;

enum API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) GKVoiceChatPlayerState : NSInteger {
    GKVoiceChatPlayerConnected,
    GKVoiceChatPlayerDisconnected,
    GKVoiceChatPlayerSpeaking,
    GKVoiceChatPlayerSilent,
    GKVoiceChatPlayerConnecting
};
@class GKPlayer;

API_DEPRECATED("No longer supported.", ios(4.1, 18.0), macos(10.8, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface GKVoiceChat : NSObject
- (void)start;
- (void)stop;
- (void)setPlayer:(nonnull GKPlayer *)player muted:(BOOL)isMuted API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (copy, atomic) void (^playerVoiceChatStateDidChangeHandler)(GKPlayer * _Nonnull __strong, GKVoiceChatPlayerState) API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, copy, atomic) NSString * _Nonnull name;
@property (getter=isActive, assign, atomic) BOOL active;
@property (assign, atomic) float volume;
@property (readonly, atomic) NSArray<GKPlayer *> *players API_DEPRECATED("No longer supported.", ios(8.0, 18.0), macos(10.10, 15.0), tvos(9.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
+ (BOOL)isVoIPAllowed;
@end

@interface GKVoiceChat(Deprecated)
@property (copy, atomic) void (^ _Nonnull playerStateUpdateHandler)(NSString * _Nonnull __strong, GKVoiceChatPlayerState) API_DEPRECATED("No longer supported.", ios(4.1, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

@interface GKVoiceChat(Obsoleted)
@property (readonly, atomic, nullable) NSArray<NSString *> *playerIDs API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
- (void)setMute:(BOOL)isMuted forPlayer:(nonnull NSString *)playerID API_DEPRECATED("No longer supported.", ios(5.0, 8.0), macos(10.8, 10.10)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
