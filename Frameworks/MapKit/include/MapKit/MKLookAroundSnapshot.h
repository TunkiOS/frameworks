#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <AppKit/NSImage.h>

#ifdef __cplusplus
extern "C" {
#endif

/// An image of a street.
API_AVAILABLE(ios(16.0), macos(13.0)) API_UNAVAILABLE(watchos, tvos)
@interface MKLookAroundSnapshot : NSObject
/// The image.
@property (readonly, nonatomic) NSImage * _Nonnull image;
@end

#ifdef __cplusplus
}
#endif
