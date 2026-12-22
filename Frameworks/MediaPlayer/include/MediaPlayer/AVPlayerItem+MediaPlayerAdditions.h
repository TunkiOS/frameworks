#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <AVFoundation/AVPlayerItem.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(macos, watchos)
@interface AVPlayerItem(MPAdditions)
@property (copy, nonatomic, nullable) NSDictionary<NSString *,id> *nowPlayingInfo API_AVAILABLE(ios(16.0), tvos(16.0)) API_UNAVAILABLE(macos, watchos);
@end

#ifdef __cplusplus
}
#endif
