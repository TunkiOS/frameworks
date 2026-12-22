#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <AVFoundation/AVFoundation.h>
#import <AVFoundation/AVMediaSelectionGroup.h>
#import <AVFoundation/AVMediaSelection.h>
#import <AVFoundation/AVMediaFormat.h>

@class MPNowPlayingInfoLanguageOption;
@class MPNowPlayingInfoLanguageOptionGroup;

@interface AVMediaSelectionOption(MPNowPlayingInfoLanguageOptionAdditions)
- (nullable MPNowPlayingInfoLanguageOption *)makeNowPlayingInfoLanguageOption;
@end

@interface AVMediaSelectionGroup(MPNowPlayingInfoLanguageOptionAdditions)
- (nonnull MPNowPlayingInfoLanguageOptionGroup *)makeNowPlayingInfoLanguageOptionGroup;
@end
