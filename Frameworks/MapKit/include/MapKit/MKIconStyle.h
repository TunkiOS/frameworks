#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX

#ifdef __cplusplus
extern "C" {
#endif

/// How the icon of a thing on the map looks.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKIconStyle : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
/// The color behind the picture.
@property (readonly, nonatomic) UIColor * _Nonnull backgroundColor;
/// The picture of the icon.
@property (readonly, nonatomic) UIImage * _Nonnull image;
@end

#ifdef __cplusplus
}
#endif
#endif
