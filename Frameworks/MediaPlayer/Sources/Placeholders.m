// Placeholder bodies for what MediaPlayer declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MediaPlayer/MediaPlayer.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"CoreMedia\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MediaPlayer: %s is not implemented\n", name);
    abort();
}


@implementation MPChangeLanguageOptionCommandEvent
- (MPNowPlayingInfoLanguageOption *)languageOption { Stop(__func__); }
- (MPChangeLanguageOptionSetting)setting { Stop(__func__); }
@end

@implementation MPChangePlaybackPositionCommand
@end

@implementation MPChangePlaybackPositionCommandEvent
- (NSTimeInterval)positionTime { Stop(__func__); }
@end

@implementation MPChangePlaybackRateCommand
- (NSArray<NSNumber *> *)supportedPlaybackRates { Stop(__func__); }
- (void)setSupportedPlaybackRates:(NSArray<NSNumber *> *)value { Stop(__func__); }
@end

@implementation MPChangePlaybackRateCommandEvent
- (float)playbackRate { Stop(__func__); }
@end

@implementation MPChangeRepeatModeCommand
- (MPRepeatType)currentRepeatType { Stop(__func__); }
- (void)setCurrentRepeatType:(MPRepeatType)value { Stop(__func__); }
@end

@implementation MPChangeRepeatModeCommandEvent
- (MPRepeatType)repeatType { Stop(__func__); }
- (BOOL)preservesRepeatMode { Stop(__func__); }
@end

@implementation MPChangeShuffleModeCommand
- (MPShuffleType)currentShuffleType { Stop(__func__); }
- (void)setCurrentShuffleType:(MPShuffleType)value { Stop(__func__); }
@end

@implementation MPChangeShuffleModeCommandEvent
- (MPShuffleType)shuffleType { Stop(__func__); }
- (BOOL)preservesShuffleMode { Stop(__func__); }
@end

@implementation MPContentItem
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)subtitle { Stop(__func__); }
- (void)setSubtitle:(NSString *)value { Stop(__func__); }
- (MPMediaItemArtwork *)artwork { Stop(__func__); }
- (void)setArtwork:(MPMediaItemArtwork *)value { Stop(__func__); }
- (float)playbackProgress { Stop(__func__); }
- (void)setPlaybackProgress:(float)value { Stop(__func__); }
- (BOOL)isStreamingContent { Stop(__func__); }
- (void)setStreamingContent:(BOOL)value { Stop(__func__); }
- (BOOL)isExplicitContent { Stop(__func__); }
- (void)setExplicitContent:(BOOL)value { Stop(__func__); }
- (BOOL)isContainer { Stop(__func__); }
- (void)setContainer:(BOOL)value { Stop(__func__); }
- (BOOL)isPlayable { Stop(__func__); }
- (void)setPlayable:(BOOL)value { Stop(__func__); }
@end

@implementation MPFeedbackCommand
- (BOOL)isActive { Stop(__func__); }
- (void)setActive:(BOOL)value { Stop(__func__); }
- (NSString *)localizedTitle { Stop(__func__); }
- (void)setLocalizedTitle:(NSString *)value { Stop(__func__); }
- (NSString *)localizedShortTitle { Stop(__func__); }
- (void)setLocalizedShortTitle:(NSString *)value { Stop(__func__); }
@end

@implementation MPFeedbackCommandEvent
- (BOOL)isNegative { Stop(__func__); }
@end

@implementation MPMediaItemAnimatedArtwork
- (nonnull instancetype)initWithArtworkID:(nonnull NSString *)artworkID previewImageRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSImage * _Nullable)))previewImageRequestHandler videoAssetFileURLRequestHandler:(nonnull void (^)(CGSize, void (^ _Nonnull)(NSURL * _Nullable)))videoAssetFileURLRequestHandler { Stop(__func__); }
@end

@implementation MPMediaItemArtwork
- (nonnull instancetype)initWithBoundsSize:(CGSize)boundsSize requestHandler:(nonnull NSImage * _Nonnull (^)(CGSize))requestHandler { Stop(__func__); }
- (nullable NSImage *)imageWithSize:(CGSize)size { Stop(__func__); }
- (CGRect)bounds { Stop(__func__); }
- (CGRect)imageCropRect { Stop(__func__); }
@end

@implementation MPNowPlayingInfoCenter
+ (nonnull MPNowPlayingInfoCenter *)defaultCenter { Stop(__func__); }
- (NSDictionary<NSString *,id> *)nowPlayingInfo { Stop(__func__); }
- (void)setNowPlayingInfo:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
- (MPNowPlayingPlaybackState)playbackState { Stop(__func__); }
- (void)setPlaybackState:(MPNowPlayingPlaybackState)value { Stop(__func__); }
+ (NSArray<NSString *> *)supportedAnimatedArtworkKeys { Stop(__func__); }
@end

@implementation MPNowPlayingInfoLanguageOption
- (nonnull instancetype)initWithType:(MPNowPlayingInfoLanguageOptionType)languageOptionType languageTag:(nonnull NSString *)languageTag characteristics:(nullable NSArray<NSString *> *)languageOptionCharacteristics displayName:(nonnull NSString *)displayName identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (BOOL)isAutomaticLegibleLanguageOption { Stop(__func__); }
- (BOOL)isAutomaticAudibleLanguageOption { Stop(__func__); }
- (MPNowPlayingInfoLanguageOptionType)languageOptionType { Stop(__func__); }
- (NSString *)languageTag { Stop(__func__); }
- (NSArray<NSString *> *)languageOptionCharacteristics { Stop(__func__); }
- (NSString *)displayName { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end

@implementation MPNowPlayingInfoLanguageOptionGroup
- (nonnull instancetype)initWithLanguageOptions:(nonnull NSArray<MPNowPlayingInfoLanguageOption *> *)languageOptions defaultLanguageOption:(nullable MPNowPlayingInfoLanguageOption *)defaultLanguageOption allowEmptySelection:(BOOL)allowEmptySelection { Stop(__func__); }
- (NSArray<MPNowPlayingInfoLanguageOption *> *)languageOptions { Stop(__func__); }
- (MPNowPlayingInfoLanguageOption *)defaultLanguageOption { Stop(__func__); }
- (BOOL)allowEmptySelection { Stop(__func__); }
@end

@implementation MPRatingCommand
- (float)minimumRating { Stop(__func__); }
- (void)setMinimumRating:(float)value { Stop(__func__); }
- (float)maximumRating { Stop(__func__); }
- (void)setMaximumRating:(float)value { Stop(__func__); }
@end

@implementation MPRatingCommandEvent
- (float)rating { Stop(__func__); }
@end

@implementation MPRemoteCommand
- (BOOL)isEnabled { Stop(__func__); }
- (void)setEnabled:(BOOL)value { Stop(__func__); }
- (void)addTarget:(nonnull id)target action:(nonnull SEL)action { Stop(__func__); }
- (void)removeTarget:(nonnull id)target action:(nullable SEL)action { Stop(__func__); }
- (void)removeTarget:(nullable id)target { Stop(__func__); }
- (nonnull id)addTargetWithHandler:(nonnull MPRemoteCommandHandlerStatus (^)(MPRemoteCommandEvent * _Nonnull))handler { Stop(__func__); }
@end

@implementation MPRemoteCommandCenter
- (MPRemoteCommand *)pauseCommand { Stop(__func__); }
- (MPRemoteCommand *)playCommand { Stop(__func__); }
- (MPRemoteCommand *)stopCommand { Stop(__func__); }
- (MPRemoteCommand *)togglePlayPauseCommand { Stop(__func__); }
- (MPRemoteCommand *)enableLanguageOptionCommand { Stop(__func__); }
- (MPRemoteCommand *)disableLanguageOptionCommand { Stop(__func__); }
- (MPChangePlaybackRateCommand *)changePlaybackRateCommand { Stop(__func__); }
- (MPChangeRepeatModeCommand *)changeRepeatModeCommand { Stop(__func__); }
- (MPChangeShuffleModeCommand *)changeShuffleModeCommand { Stop(__func__); }
- (MPRemoteCommand *)nextTrackCommand { Stop(__func__); }
- (MPRemoteCommand *)previousTrackCommand { Stop(__func__); }
- (MPSkipIntervalCommand *)skipForwardCommand { Stop(__func__); }
- (MPSkipIntervalCommand *)skipBackwardCommand { Stop(__func__); }
- (MPRemoteCommand *)seekForwardCommand { Stop(__func__); }
- (MPRemoteCommand *)seekBackwardCommand { Stop(__func__); }
- (MPChangePlaybackPositionCommand *)changePlaybackPositionCommand { Stop(__func__); }
- (MPRatingCommand *)ratingCommand { Stop(__func__); }
- (MPFeedbackCommand *)likeCommand { Stop(__func__); }
- (MPFeedbackCommand *)dislikeCommand { Stop(__func__); }
- (MPFeedbackCommand *)bookmarkCommand { Stop(__func__); }
+ (nonnull MPRemoteCommandCenter *)sharedCommandCenter { Stop(__func__); }
@end

@implementation MPRemoteCommandEvent
- (MPRemoteCommand *)command { Stop(__func__); }
- (NSTimeInterval)timestamp { Stop(__func__); }
@end

@implementation MPSeekCommandEvent
- (MPSeekCommandEventType)type { Stop(__func__); }
@end

@implementation MPSkipIntervalCommand
- (NSArray<NSNumber *> *)preferredIntervals { Stop(__func__); }
- (void)setPreferredIntervals:(NSArray<NSNumber *> *)value { Stop(__func__); }
@end

@implementation MPSkipIntervalCommandEvent
- (NSTimeInterval)interval { Stop(__func__); }
@end

@implementation AVMediaSelectionGroup (MediaPlayerPlaceholders)
- (nonnull MPNowPlayingInfoLanguageOptionGroup *)makeNowPlayingInfoLanguageOptionGroup { Stop(__func__); }
@end

@implementation AVMediaSelectionOption (MediaPlayerPlaceholders)
- (nullable MPNowPlayingInfoLanguageOption *)makeNowPlayingInfoLanguageOption { Stop(__func__); }
@end
