#pragma once
#import <SpriteKit/SpriteKit.h>
#if __has_include(<AVFoundation/AVAudioEngine.h>)
@class AVAudioNode;
NS_ASSUME_NONNULL_BEGIN
/// The audio node class.
SK_EXPORT API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11)) @interface SKAudioNode : SKNode <NSSecureCoding>
/// Instance method: init with av audio node.
- (instancetype)initWithAVAudioNode:(nullable AVAudioNode *)node NS_DESIGNATED_INITIALIZER;
/// Instance method: init with coder.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Instance method: init with file named.
- (instancetype)initWithFileNamed:(NSString *)name;
/// Instance method: init with url.
- (instancetype)initWithURL:(NSURL *)url;
/// The av audio node.
@property (nonatomic, retain, nullable) AVAudioNode *avAudioNode;
/// Whether autoplay looped.
@property (nonatomic, assign) BOOL autoplayLooped;
/// Whether it is positional.
@property (nonatomic, assign, getter=isPositional) BOOL positional;
@end
/// Additions to action class (audio node).
@interface SKAction (SKAudioNode)
/// Class method: stereo pan to duration.
+ (SKAction *)stereoPanTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: stereo pan by duration.
+ (SKAction *)stereoPanBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change reverb to duration.
+ (SKAction *)changeReverbTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change reverb by duration.
+ (SKAction *)changeReverbBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change obstruction to duration.
+ (SKAction *)changeObstructionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change obstruction by duration.
+ (SKAction *)changeObstructionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change occlusion to duration.
+ (SKAction *)changeOcclusionTo:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Class method: change occlusion by duration.
+ (SKAction *)changeOcclusionBy:(float)v duration:(NSTimeInterval)duration API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
@end
NS_ASSUME_NONNULL_END
#endif
