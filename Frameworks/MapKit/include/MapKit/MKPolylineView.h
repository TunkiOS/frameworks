#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKPolyline.h>
#import <MapKit/MKOverlayPathView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The view that draws a line, before there were renderers.
API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKPolylineView : MKOverlayPathView
/// Makes the view of a line.
- (instancetype)initWithPolyline:(MKPolyline *)polyline API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The line that is drawn.
@property (readonly, nonatomic) MKPolyline *polyline API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
@end

#ifdef __cplusplus
}
#endif
#endif
