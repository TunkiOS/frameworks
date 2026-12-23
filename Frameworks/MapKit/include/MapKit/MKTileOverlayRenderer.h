#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayRenderer.h>
#import <MapKit/MKTileOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Draws tiles.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKTileOverlayRenderer : MKOverlayRenderer
/// Makes one for some tiles.
- (nonnull instancetype)initWithTileOverlay:(nonnull MKTileOverlay *)overlay;
/// Fetches the tiles again.
- (void)reloadData;
@end

#ifdef __cplusplus
}
#endif
