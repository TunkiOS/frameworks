#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

/// What someone listens to can go on elsewhere.
@interface NSUserActivity(MediaPlayerAdditions)
/// What the program knows it by.
@property (copy, nonatomic, nullable) NSString *externalMediaContentIdentifier API_AVAILABLE(ios(10.1), tvos(10.0.1)) API_UNAVAILABLE(macos, watchos);
@end
