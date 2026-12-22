#pragma once
#import <SpriteKit/SpriteKit.h>
#if __has_include(<AVFoundation/AVAudioEngine.h>)
@class AVAudioNode;
NS_ASSUME_NONNULL_BEGIN
/// A node that plays a sound, optionally heard from its place in the scene relative to the scene's listener.
/// See https://developer.apple.com/documentation/spritekit/skaudionode
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKAudioNode : SKNode <NSSecureCoding>
/// Makes a node around an AVFoundation audio node. Ours keeps the audio node but does not play through it yet.
- (instancetype)initWithAVAudioNode:(nullable AVAudioNode *)node NS_DESIGNATED_INITIALIZER;
/// Restores an audio node from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Makes a node that plays a sound file from the app's resources.
- (instancetype)initWithFileNamed:(NSString *)name;
/// Makes a node that plays the sound file at the URL.
- (instancetype)initWithURL:(NSURL *)url;
/// The AVFoundation audio node the node was made with, if any.
@property (nonatomic, retain, nullable) AVAudioNode *avAudioNode;
/// Whether the sound starts by itself and repeats for as long as the node is in a scene. YES by default; set it to NO to start the sound with a play action.
@property (nonatomic, assign) BOOL autoplayLooped;
/// Whether the sound's loudness and pan follow the node's place relative to the scene's listener node.
@property (nonatomic, assign, getter=isPositional) BOOL positional;
@end
/// Actions that change how an audio node's sound is heard. They run only on audio nodes.
@interface SKAction (SKAudioNode)
/// Moves the stereo pan to a value from -1 (left) to 1 (right) over the duration.
+ (SKAction *)stereoPanTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the stereo pan by an amount over the duration.
+ (SKAction *)stereoPanBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the reverb level to a value over the duration. Ours does not change the sound yet: it only takes the duration.
+ (SKAction *)changeReverbTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the reverb level by an amount over the duration. Ours only takes the duration so far.
+ (SKAction *)changeReverbBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the obstruction level, which muffles the direct sound, to a value over the duration. Ours only takes the duration so far.
+ (SKAction *)changeObstructionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the obstruction level by an amount over the duration. Ours only takes the duration so far.
+ (SKAction *)changeObstructionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the occlusion level, which muffles both direct and reflected sound, to a value over the duration. Ours only takes the duration so far.
+ (SKAction *)changeOcclusionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Moves the occlusion level by an amount over the duration. Ours only takes the duration so far.
+ (SKAction *)changeOcclusionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
NS_ASSUME_NONNULL_END
#endif
