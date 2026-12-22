#pragma once
#include <os/availability.h>
#import <SceneKit/SCNNode.h>

@class AVAudioNode;

#ifdef __cplusplus
extern "C" {
#endif

/// A sound file and how to play it.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNAudioSource : NSObject <NSCopying, NSSecureCoding>
/// Makes one from a file of the main bundle.
- (nullable instancetype)initWithFileNamed:(nonnull NSString *)name;
/// Makes one from a file.
- (nullable instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
/// One from a file of the main bundle, the same each time.
+ (nullable instancetype)audioSourceNamed:(nonnull NSString *)fileName;
/// Whether how it sounds depends on where it is.
@property (getter=isPositional, nonatomic) BOOL positional;
/// How loud it is; 1 is as recorded.
@property (nonatomic) float volume;
/// How fast it plays; 1 is as recorded.
@property (nonatomic) float rate;
/// How much of it is echo, from 0 to 1.
@property (nonatomic) float reverbBlend;
/// Whether it starts again at the end.
@property (nonatomic) BOOL loops;
/// Whether it is read while it plays, and not all at first.
@property (nonatomic) BOOL shouldStream;
/// Reads the whole sound now.
- (void)load;
@end

/// Plays a sound from a node.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(9.0))
@interface SCNAudioPlayer : NSObject
/// Not for use; a player needs something to play.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one for a sound file.
- (nonnull instancetype)initWithSource:(nonnull SCNAudioSource *)source __attribute__((objc_designated_initializer));
/// Makes one for a node of an audio engine.
- (nonnull instancetype)initWithAVAudioNode:(nonnull AVAudioNode *)audioNode __attribute__((objc_designated_initializer));
/// Makes one for a sound file.
+ (nonnull instancetype)audioPlayerWithSource:(nonnull SCNAudioSource *)source;
/// Makes one for a node of an audio engine.
+ (nonnull instancetype)audioPlayerWithAVAudioNode:(nonnull AVAudioNode *)audioNode;
/// Run before it plays.
@property (copy, nonatomic, nullable) void (^willStartPlayback)(void);
/// Run once it has played.
@property (copy, nonatomic, nullable) void (^didFinishPlayback)(void);
/// The audio engine's node that plays.
@property (readonly, nonatomic, nullable) AVAudioNode *audioNode;
/// The sound file.
@property (readonly, nonatomic, nullable) SCNAudioSource *audioSource;
@end

/// Sounds from a node.
@interface SCNNode(SCNAudioSupport)
/// Adds a player and starts it.
- (void)addAudioPlayer:(nonnull SCNAudioPlayer *)player API_AVAILABLE(macos(10.11), ios(9.0));
/// Stops all players and takes them away.
- (void)removeAllAudioPlayers API_AVAILABLE(macos(10.11), ios(9.0));
/// Stops a player and takes it away.
- (void)removeAudioPlayer:(nonnull SCNAudioPlayer *)player API_AVAILABLE(macos(10.11), ios(9.0));
/// The players here.
@property (readonly, nonatomic) NSArray<SCNAudioPlayer *> * _Nonnull audioPlayers API_AVAILABLE(ios(9.0), macos(10.11));
@end

#ifdef __cplusplus
}
#endif
