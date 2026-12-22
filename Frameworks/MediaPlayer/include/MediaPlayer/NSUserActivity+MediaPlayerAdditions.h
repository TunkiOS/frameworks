#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

@interface NSUserActivity(MediaPlayerAdditions)
@property (copy, nonatomic, nullable) NSString *externalMediaContentIdentifier API_AVAILABLE(ios(10.1), tvos(10.0.1)) API_UNAVAILABLE(macos, watchos);
@end
