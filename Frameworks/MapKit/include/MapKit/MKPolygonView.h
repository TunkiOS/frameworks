#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKPolygon.h>
#import <MapKit/MKOverlayPathView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The view that draws a polygon and its holes, before there were renderers.
API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKPolygonView : MKOverlayPathView
/// Makes the view of a polygon.
- (instancetype)initWithPolygon:(MKPolygon *)polygon API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The polygon that is drawn.
@property (readonly, nonatomic) MKPolygon *polygon API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
@end

#ifdef __cplusplus
}
#endif
#endif
