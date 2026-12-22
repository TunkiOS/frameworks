#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKOverlayRenderer.h>
#import <MapKit/MKTileOverlay.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.9), tvos(9.2)) API_UNAVAILABLE(watchos)
@interface MKTileOverlayRenderer : MKOverlayRenderer
- (nonnull instancetype)initWithTileOverlay:(nonnull MKTileOverlay *)overlay;
- (void)reloadData;
@end

#ifdef __cplusplus
}
#endif
