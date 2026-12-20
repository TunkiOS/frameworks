#pragma once
#import <SpriteKit/SpriteKit.h>
#if __has_include(<AVFoundation/AVAudioEngine.h>)
@class AVAudioNode;
NS_ASSUME_NONNULL_BEGIN
/// A node that plays audio, optionally positioned in the scene so that sound varies with the listener.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKAudioNode : SKNode <NSSecureCoding>
/// Initializes the node around an existing audio engine node, or nil to set one later.
- (instancetype)initWithAVAudioNode:(nullable AVAudioNode *)node NS_DESIGNATED_INITIALIZER;
/// Initializes the node by decoding it from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Initializes the node to play the audio file with the given name from the app bundle.
- (instancetype)initWithFileNamed:(NSString *)name;
/// Initializes the node to play the audio file at the given URL.
- (instancetype)initWithURL:(NSURL *)url;
/// The audio engine node that supplies this node's sound.
@property (nonatomic, retain, nullable) AVAudioNode *avAudioNode;
/// Whether the sound starts playing automatically when the node is added to a scene and repeats continuously.
@property (nonatomic, assign) BOOL autoplayLooped;
/// Whether the sound is spatialized according to the node's position relative to the scene's listener.
@property (nonatomic, assign, getter=isPositional) BOOL positional;
@end
/// Actions that adjust spatial audio properties of an audio node.
@interface SKAction (SKAudioNode)
/// Creates an action that animates the stereo pan to an absolute value, from -1.0 (left) to 1.0 (right).
+ (SKAction *)stereoPanTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes the stereo pan by a relative amount.
+ (SKAction *)stereoPanBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that animates the reverb level to an absolute value.
+ (SKAction *)changeReverbTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes the reverb level by a relative amount.
+ (SKAction *)changeReverbBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that animates the obstruction level to an absolute value.
+ (SKAction *)changeObstructionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes the obstruction level by a relative amount.
+ (SKAction *)changeObstructionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that animates the occlusion level to an absolute value.
+ (SKAction *)changeOcclusionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates an action that changes the occlusion level by a relative amount.
+ (SKAction *)changeOcclusionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
NS_ASSUME_NONNULL_END
#endif
