#pragma once
#include <os/availability.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <CoreMedia/CoreMedia.h>
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#import <AVKit/AVKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVPlaybackUserInterfacePlaybackState : NSInteger;
typedef enum AVPlaybackUserInterfacePlaybackState AVPlaybackUserInterfacePlaybackState;
/// What a player does besides playing.
enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) AVPlaybackUserInterfacePlaybackState : NSInteger {
    /// Nothing more.
    AVPlaybackUserInterfacePlaybackStateNormal = 0,
    /// It runs through the content fast.
    AVPlaybackUserInterfacePlaybackStateScanning = 1,
    /// Its position is being dragged.
    AVPlaybackUserInterfacePlaybackStateScrubbing = 2,
};

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVPlaybackUserInterfaceSeekCapabilities : NSUInteger;
typedef enum AVPlaybackUserInterfaceSeekCapabilities AVPlaybackUserInterfaceSeekCapabilities;
/// The ways to move in the content.
enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) AVPlaybackUserInterfaceSeekCapabilities : NSUInteger {
    /// There are none.
    AVPlaybackUserInterfaceSeekCapabilitiesNone = 0,
    /// Running forward fast.
    AVPlaybackUserInterfaceSeekCapabilitiesScanForward = 1 << 0,
    /// Running backward fast.
    AVPlaybackUserInterfaceSeekCapabilitiesScanBackward = 1 << 1,
    /// Going to a time.
    AVPlaybackUserInterfaceSeekCapabilitiesSeek = 1 << 2,
};

enum __attribute__((enum_extensibility(open))) AVPlaybackUserInterfaceTimelineSegmentType : NSInteger;
typedef enum AVPlaybackUserInterfaceTimelineSegmentType AVPlaybackUserInterfaceTimelineSegmentType;
/// What a part of the content is.
enum API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) AVPlaybackUserInterfaceTimelineSegmentType : NSInteger {
    /// The content itself.
    AVPlaybackUserInterfaceTimelineSegmentTypePrimary = 0,
    /// An advertisement.
    AVPlaybackUserInterfaceTimelineSegmentTypeAdvertisement = 1,
    /// Something extra.
    AVPlaybackUserInterfaceTimelineSegmentTypeBonus = 2,
    /// The credits.
    AVPlaybackUserInterfaceTimelineSegmentTypeCredits = 3,
    /// The opening.
    AVPlaybackUserInterfaceTimelineSegmentTypeIntro = 4,
    /// What happened before.
    AVPlaybackUserInterfaceTimelineSegmentTypeRecap = 5,
    /// A trailer.
    AVPlaybackUserInterfaceTimelineSegmentTypeTrailer = 6,
    /// Something else.
    AVPlaybackUserInterfaceTimelineSegmentTypeOther = 7,
};

NS_ASSUME_NONNULL_BEGIN

/// A part of the content.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable")))
@interface AVPlaybackUserInterfaceTimelineSegment : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// When it is.
@property (nonatomic, readonly) CMTimeRange timeRange;
/// What it is.
@property (nonatomic, readonly) AVPlaybackUserInterfaceTimelineSegmentType segmentType;
/// Whether the timeline shows where it is.
@property (nonatomic, readonly, getter=isMarked) BOOL marked;
/// Whether it has to be played through.
@property (nonatomic, readonly) BOOL requiresLinearPlayback;
/// The program's name for it.
@property (nonatomic, readonly, copy, nullable) NSString *identifier;
/// Makes one.
- (instancetype)initWithTimeRange:(CMTimeRange)timeRange segmentType:(AVPlaybackUserInterfaceTimelineSegmentType)segmentType marked:(BOOL)marked requiresLinearPlayback:(BOOL)requiresLinearPlayback identifier:(nullable NSString *)identifier __attribute__((objc_designated_initializer));
@end

/// A choice of sound or subtitles.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable")))
@interface AVPlaybackUserInterfaceMediaSelectionOption : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// Its name for people.
@property (nonatomic, readonly, copy) NSString *displayName;
/// The program's name for it.
@property (nonatomic, readonly, copy) NSString *identifier;
/// Its language, as a BCP 47 tag.
@property (nonatomic, readonly, copy, nullable) NSString *extendedLanguageTag __attribute__((swift_private));
/// What it is like.
@property (nonatomic, readonly, copy) NSArray<AVMediaCharacteristic> *mediaCharacteristics;
/// Makes one.
- (instancetype)initWithDisplayName:(NSString *)displayName identifier:(NSString *)identifier extendedLanguageTag:(nullable NSString *)extendedLanguageTag mediaCharacteristics:(NSArray<AVMediaCharacteristic> *)mediaCharacteristics __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@end

@class AVPlaybackUserInterfaceContentURLArtwork;

/// A picture of the content.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable")))
@interface AVPlaybackUserInterfaceContentArtwork : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// Its size.
@property (nonatomic, readonly) CGSize size;
/// Makes one of a picture at a URL.
+ (AVPlaybackUserInterfaceContentURLArtwork *)artworkWithURL:(NSURL *)url contentType:(UTType *)type size:(CGSize)size __attribute__((swift_name("artwork(url:contentType:size:)")));
@end

/// A picture at a URL.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable")))
@interface AVPlaybackUserInterfaceContentURLArtwork : AVPlaybackUserInterfaceContentArtwork
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// Where it is.
@property (nonatomic, readonly, copy) NSURL *url;
/// What kind of file it is.
@property (nonatomic, readonly, copy) UTType *contentType;
@end

/// What the video is like.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable"))) __attribute__((swift_private))
@interface AVPlaybackUserInterfaceContentVideoProperties : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// The size it is shown at.
@property (nonatomic, readonly) CGSize presentationSize;
/// Makes them.
- (instancetype)initWithPresentationSize:(CGSize)presentationSize __attribute__((objc_designated_initializer));
@end

/// What to make metadata from.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_private))
@interface AVPlaybackUserInterfaceContentMetadataTemplate : NSObject <NSCopying, NSSecureCoding>
/// What the video is like.
@property (nonatomic, readwrite, copy, nullable) AVPlaybackUserInterfaceContentVideoProperties *videoProperties;
/// The title.
@property (nonatomic, readwrite, copy, nullable) NSString *title;
/// The line under the title.
@property (nonatomic, readwrite, copy, nullable) NSString *subtitle;
/// The same picture, in different sizes or formats.
@property (nonatomic, readwrite, copy) NSArray<AVPlaybackUserInterfaceContentArtwork *> *artworkRepresentations;
@end

/// What the content is.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable"))) __attribute__((swift_private))
@interface AVPlaybackUserInterfaceContentMetadata : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// What the video is like.
@property (nonatomic, readonly, copy, nullable) AVPlaybackUserInterfaceContentVideoProperties *videoProperties;
/// The title.
@property (nonatomic, readonly, copy, nullable) NSString *title;
/// The line under the title.
@property (nonatomic, readonly, copy, nullable) NSString *subtitle;
/// The same picture, in different sizes or formats.
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceContentArtwork *> *artworkRepresentations;
/// Makes it.
- (instancetype)initWithVideoProperties:(nullable AVPlaybackUserInterfaceContentVideoProperties *)videoProperties title:(nullable NSString *)title subtitle:(nullable NSString *)subtitle artworkRepresentations:(NSArray<AVPlaybackUserInterfaceContentArtwork *> *)artworkRepresentations __attribute__((objc_designated_initializer));
/// Makes it with what a template has now; without one, it is empty.
- (instancetype)initWithTemplate:(nullable AVPlaybackUserInterfaceContentMetadataTemplate *)metadataTemplate;
@end

/// Where a player was at some time.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@Sendable")))
@interface AVPlaybackUserInterfacePlaybackPosition : NSObject <NSCopying, NSSecureCoding>
- (instancetype)init __attribute__((unavailable));
+ (instancetype)new __attribute__((unavailable));
/// The time in the content.
@property (nonatomic, readonly) CMTime position;
/// The host clock's time then.
@property (nonatomic, readonly) CMTime hostTime;
/// How fast it played.
@property (nonatomic, readonly) float rate;
/// Makes one.
- (instancetype)initWithPosition:(CMTime)position hostTime:(CMTime)hostTime rate:(float)rate __attribute__((objc_designated_initializer));
@end

/// What can be played and paused.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfacePlaybackControllable <NSObject>
/// Whether it can play.
@property (nonatomic, readonly, getter=isReady) BOOL ready;
/// Whether it plays.
@property (nonatomic, readwrite, getter=isPlaying) BOOL playing;
/// Whether it waits for more.
@property (nonatomic, readonly, getter=isBuffering) BOOL buffering;
/// How fast it plays.
@property (nonatomic, readwrite) float playbackSpeed;
/// How fast it runs through the content.
@property (nonatomic, readwrite) float scanSpeed;
/// What it does besides playing.
@property (nonatomic, readwrite) AVPlaybackUserInterfacePlaybackState state;
/// The ways to move in it.
@property (nonatomic, readonly) AVPlaybackUserInterfaceSeekCapabilities supportedSeekCapabilities;
/// Whether it is live.
@property (nonatomic, readonly) BOOL containsLiveStreamingContent;
/// Why it can't play.
@property (nonatomic, readonly, strong, nullable) NSError *error;
@end

/// What has a time to go to.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfaceTimeControllable <NSObject>
/// When the content is.
@property (nonatomic, readonly) CMTimeRange timeRange;
/// Where it is.
@property (nonatomic, readonly, copy) AVPlaybackUserInterfacePlaybackPosition *playbackPosition;
/// Goes to a time, or as near to it as the tolerance.
- (void)seekToPosition:(CMTime)position tolerance:(CMTime)tolerance;
/// Its parts.
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceTimelineSegment *> *segments;
/// The part it is in.
@property (nonatomic, readonly, copy) AVPlaybackUserInterfaceTimelineSegment *currentSegment;
/// The times it can go to.
@property (nonatomic, readonly, copy, nullable) NSArray<NSValue *> *seekableTimeRanges;
@end

/// What has sound and subtitles to choose from.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfaceMediaSelectionControllable <NSObject>
/// The sound chosen.
@property (nonatomic, readwrite, copy, nullable) AVPlaybackUserInterfaceMediaSelectionOption *currentAudioOption;
/// The audio description chosen.
@property (nonatomic, readwrite, copy, nullable) AVPlaybackUserInterfaceMediaSelectionOption *currentAudioDescriptionOption;
/// The subtitles chosen.
@property (nonatomic, readwrite, copy, nullable) AVPlaybackUserInterfaceMediaSelectionOption *currentLegibleOption;
/// The sounds.
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceMediaSelectionOption *> *audioOptions;
/// The audio descriptions.
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceMediaSelectionOption *> *audioDescriptionOptions;
/// The subtitles.
@property (nonatomic, readonly, copy) NSArray<AVPlaybackUserInterfaceMediaSelectionOption *> *legibleOptions;
@end

/// What has a volume.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfaceVolumeControllable <NSObject>
/// Whether it has sound.
@property (nonatomic, readonly) BOOL hasAudio;
/// Whether it is silent.
@property (nonatomic, readwrite, getter=isMuted) BOOL muted;
/// How loud it is.
@property (nonatomic, readwrite) float volume;
@end

/// What says what it plays.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfaceMetadataProviding <NSObject>
/// What it plays.
@property (nonatomic, readonly, copy) AVPlaybackUserInterfaceContentMetadata *metadata;
@end

/// All of what controls for playing need.
API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(tvos, visionos, macos, watchos) __attribute__((swift_attr("@MainActor"))) __attribute__((swift_private))
@protocol AVPlaybackUserInterfaceControllable <AVPlaybackUserInterfaceTimeControllable, AVPlaybackUserInterfacePlaybackControllable, AVPlaybackUserInterfaceMediaSelectionControllable, AVPlaybackUserInterfaceVolumeControllable, AVPlaybackUserInterfaceMetadataProviding>
@end

NS_ASSUME_NONNULL_END

#ifdef __cplusplus
}
#endif
