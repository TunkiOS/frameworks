#pragma once
@class AVPlayer;
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that shows a playing video as a rectangle in the scene.
/// See https://developer.apple.com/documentation/spritekit/skvideonode
SK_EXPORT @interface SKVideoNode : SKNode
/// Class form of `initWithAVPlayer:`.
+ (SKVideoNode *)videoNodeWithAVPlayer:(AVPlayer*)player;
/// Older name of `videoNodeWithFileNamed:`.
+ (SKVideoNode *)videoNodeWithVideoFileNamed:(NSString *)videoFile NS_DEPRECATED(10_8, 10_11, 7_0, 9_0);
/// Class form of `initWithFileNamed:`.
+ (SKVideoNode *)videoNodeWithFileNamed:(NSString *)videoFile API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Older name of `videoNodeWithURL:`.
+ (SKVideoNode *)videoNodeWithVideoURL:(NSURL *)videoURL NS_DEPRECATED(10_8, 10_11, 7_0, 9_0);
/// Class form of `initWithURL:`.
+ (SKVideoNode *)videoNodeWithURL:(NSURL *)videoURL API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Makes a node that shows what an existing player plays; the program controls playback through the player.
- (instancetype)initWithAVPlayer:(AVPlayer*)player NS_DESIGNATED_INITIALIZER;
/// Older name of `initWithFileNamed:`.
- (instancetype)initWithVideoFileNamed:(NSString *)videoFile NS_DESIGNATED_INITIALIZER NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// Makes a node that plays a video file from the app's resources.
- (instancetype)initWithFileNamed:(NSString *)videoFile NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Older name of `initWithURL:`.
- (instancetype)initWithVideoURL:(NSURL *)url NS_DESIGNATED_INITIALIZER NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// Makes a node that plays the video file at the URL.
- (instancetype)initWithURL:(NSURL *)url NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Restores a video node from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Starts the video, or plays it again from the start once it has ended.
- (void)play;
/// Stops the video where it is, so `play` resumes from there.
- (void)pause;
/// The size the video is drawn at, in points; the video's own size until one is set.
@property (nonatomic) CGSize size;
/// The point of the video placed at the node's position, as a fraction of its size; (0.5, 0.5), the center, by default.
@property (nonatomic) CGPoint anchorPoint;
@end
NS_ASSUME_NONNULL_END
