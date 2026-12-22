#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Photographs of a street.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundScene : NSObject <NSCopying>
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
