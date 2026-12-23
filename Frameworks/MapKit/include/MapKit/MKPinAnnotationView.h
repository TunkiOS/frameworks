#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKPinAnnotationColor : NSUInteger;
typedef enum MKPinAnnotationColor MKPinAnnotationColor;

/// The colors of pins, the older way.
enum API_DEPRECATED("No longer supported.", macos(10.9, 10.11)) API_UNAVAILABLE(tvos, watchos) MKPinAnnotationColor : NSUInteger {
    /// Red.
    MKPinAnnotationColorRed = 0,
    /// Green.
    MKPinAnnotationColorGreen,
    /// Purple.
    MKPinAnnotationColorPurple
};

/// A view that looks like a pin.
API_DEPRECATED("No longer supported.", macos(10.9, 13.0), ios(3.0, 16.0), tvos(9.2, 16.0)) API_UNAVAILABLE(watchos)
@interface MKPinAnnotationView : MKAnnotationView
/// The red of pins.
+ (nonnull _MKColor *)redPinColor API_AVAILABLE(ios(9.0), macos(10.11));
/// The green of pins.
+ (nonnull _MKColor *)greenPinColor API_AVAILABLE(ios(9.0), macos(10.11));
/// The purple of pins.
+ (nonnull _MKColor *)purplePinColor API_AVAILABLE(ios(9.0), macos(10.11));
/// The color of the head.
@property (atomic, strong, null_resettable) _MKColor *pinTintColor API_AVAILABLE(macos(10.11));
/// Whether it falls onto the map when it comes.
@property (nonatomic) BOOL animatesDrop;
/// The color of the head, the older way.
@property (nonatomic) MKPinAnnotationColor pinColor API_DEPRECATED("No longer supported.", macos(10.9, 10.11)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
