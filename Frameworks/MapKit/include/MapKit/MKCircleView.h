#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MapKit/MKFoundation.h>

#if !TARGET_OS_OSX
#import <MapKit/MKCircle.h>
#import <MapKit/MKOverlayPathView.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The view that draws a circle, before there were renderers.
API_DEPRECATED("No longer supported.", ios(4.0, 13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface MKCircleView : MKOverlayPathView
/// Makes the view of a circle.
- (instancetype)initWithCircle:(MKCircle *)circle API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
/// The circle that is drawn.
@property (readonly, nonatomic) MKCircle *circle API_DEPRECATED("No longer supported.", ios(4.0, 7.0));
@end

#ifdef __cplusplus
}
#endif
#endif
