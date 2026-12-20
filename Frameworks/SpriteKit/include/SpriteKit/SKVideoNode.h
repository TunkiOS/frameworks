#pragma once
@class AVPlayer;
#import <SpriteKit/SKSpriteNode.h>
#import <SpriteKit/SpriteKitBase.h>
NS_ASSUME_NONNULL_BEGIN
/// A node that plays video content.
SK_EXPORT @interface SKVideoNode : SKNode
/// Creates a video node that displays the output of an existing player.
+ (SKVideoNode *)videoNodeWithAVPlayer:(AVPlayer*)player;
/// Deprecated: creates a video node that plays a named file; use videoNodeWithFileNamed:.
+ (SKVideoNode *)videoNodeWithVideoFileNamed:(NSString *)videoFile NS_DEPRECATED(10_8, 10_11, 7_0, 9_0);
/// Creates a video node that plays a named file from the app bundle.
+ (SKVideoNode *)videoNodeWithFileNamed:(NSString *)videoFile API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Deprecated: creates a video node that plays the URL; use videoNodeWithURL:.
+ (SKVideoNode *)videoNodeWithVideoURL:(NSURL *)videoURL NS_DEPRECATED(10_8, 10_11, 7_0, 9_0);
/// Creates a video node that plays the video at the URL.
+ (SKVideoNode *)videoNodeWithURL:(NSURL *)videoURL API_AVAILABLE(ios(9.0), tvos(9.0), watchos(2.0), macos(10.11));
/// Creates a video node that displays the output of an existing player.
- (instancetype)initWithAVPlayer:(AVPlayer*)player NS_DESIGNATED_INITIALIZER;
/// Deprecated: plays a named file; use initWithFileNamed:.
- (instancetype)initWithVideoFileNamed:(NSString *)videoFile NS_DESIGNATED_INITIALIZER NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// Creates a video node that plays a named file from the app bundle.
- (instancetype)initWithFileNamed:(NSString *)videoFile NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Deprecated: plays the video at the URL; use initWithURL:.
- (instancetype)initWithVideoURL:(NSURL *)url NS_DESIGNATED_INITIALIZER NS_DEPRECATED(10_8, 10_10, 7_0, 8_0);
/// Creates a video node that plays the video at the URL.
- (instancetype)initWithURL:(NSURL *)url NS_DESIGNATED_INITIALIZER API_AVAILABLE(ios(8.0), tvos(9.0), watchos(1.0), macos(10.10));
/// Creates a video node from an archive; returns nil if decoding fails.
- (nullable instancetype)initWithCoder:(NSCoder *)aDecoder NS_DESIGNATED_INITIALIZER;
/// Starts or resumes playback.
- (void)play;
/// Pauses playback.
- (void)pause;
/// The size in points at which the video is drawn.
@property (nonatomic) CGSize size;
/// The point of the video, in unit coordinates, that sits at the node's position; (0.5, 0.5) is the center.
@property (nonatomic) CGPoint anchorPoint;
@end
NS_ASSUME_NONNULL_END
