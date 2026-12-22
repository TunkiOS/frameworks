#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <AVFoundation/AVFoundation.h>
#import <AVFoundation/AVMediaSelectionGroup.h>
#import <AVFoundation/AVMediaSelection.h>
#import <AVFoundation/AVMediaFormat.h>

@class MPNowPlayingInfoLanguageOption;
@class MPNowPlayingInfoLanguageOptionGroup;

/// Languages of a movie, for the system's controls.
@interface AVMediaSelectionOption(MPNowPlayingInfoLanguageOptionAdditions)
/// The option as the system's controls take it.
- (nullable MPNowPlayingInfoLanguageOption *)makeNowPlayingInfoLanguageOption;
@end

/// Languages of a movie, for the system's controls.
@interface AVMediaSelectionGroup(MPNowPlayingInfoLanguageOptionAdditions)
/// The options as the system's controls take them.
- (nonnull MPNowPlayingInfoLanguageOptionGroup *)makeNowPlayingInfoLanguageOptionGroup;
@end
