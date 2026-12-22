#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVKit/AVKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlaybackSpeed : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, class) NSArray<AVPlaybackSpeed *> * _Nonnull systemDefaultSpeeds;
- (nonnull instancetype)initWithRate:(float)rate localizedName:(nonnull NSString *)localizedName;
@property (readonly, nonatomic) float rate;
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
@property (readonly, nonatomic) NSString * _Nonnull localizedNumericName;
@end

#ifdef __cplusplus
}
#endif
