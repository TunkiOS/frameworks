#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <AVFoundation/AVPlayerItem.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the system shows of an item.
API_UNAVAILABLE(macos, watchos)
@interface AVPlayerItem(MPAdditions)
/// What to show while the item plays.
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *nowPlayingInfo API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macos, watchos);
@end

#ifdef __cplusplus
}
#endif
