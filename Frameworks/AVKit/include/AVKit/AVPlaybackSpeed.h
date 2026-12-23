#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AVKit/AVKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A speed to play at, with a name.
API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVPlaybackSpeed : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// The usual speeds, from twice as fast to half as fast.
@property (readonly, nonatomic, class) NSArray<AVPlaybackSpeed *> * _Nonnull systemDefaultSpeeds;
/// Makes a speed.
- (nonnull instancetype)initWithRate:(float)rate localizedName:(nonnull NSString *)localizedName;
/// How fast: 1 is normal.
@property (readonly, nonatomic) float rate;
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull localizedName;
/// Its rate as text, such as 1.5×.
@property (readonly, nonatomic) NSString * _Nonnull localizedNumericName;
@end

#ifdef __cplusplus
}
#endif
