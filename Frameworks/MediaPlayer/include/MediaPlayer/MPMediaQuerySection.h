#pragma once
#include <os/availability.h>
#import <MediaPlayer/MediaPlayerDefines.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(4.2)) __attribute__((visibility("default"))) API_UNAVAILABLE(tvos, watchos, macos)
@interface MPMediaQuerySection : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (readonly, assign, nonatomic) NSRange range;
@end

#ifdef __cplusplus
}
#endif
