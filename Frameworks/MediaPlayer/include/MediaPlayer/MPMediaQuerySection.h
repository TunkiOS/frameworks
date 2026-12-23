#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A letter next to a list, and what comes under it.
API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaQuerySection : NSObject <NSSecureCoding, NSCopying>
/// The letter.
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
/// What comes under it.
@property (readonly, assign, nonatomic) NSRange range;
@end

#ifdef __cplusplus
}
#endif
