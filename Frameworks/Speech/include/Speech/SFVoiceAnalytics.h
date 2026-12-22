#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFAcousticFeature : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSArray<NSNumber *> * _Nonnull acousticFeatureValuePerFrame;
@property (readonly, nonatomic) NSTimeInterval frameDuration;
@end

API_AVAILABLE(ios(13), macos(10.15)) API_UNAVAILABLE(tvos)
@interface SFVoiceAnalytics : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) SFAcousticFeature * _Nonnull jitter;
@property (readonly, copy, nonatomic) SFAcousticFeature * _Nonnull shimmer;
@property (readonly, copy, nonatomic) SFAcousticFeature * _Nonnull pitch;
@property (readonly, copy, nonatomic) SFAcousticFeature * _Nonnull voicing;
@end

#ifdef __cplusplus
}
#endif
