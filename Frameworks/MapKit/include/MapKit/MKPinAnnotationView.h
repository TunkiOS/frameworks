#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MKPinAnnotationColor : NSUInteger;
typedef enum MKPinAnnotationColor MKPinAnnotationColor;

enum API_DEPRECATED("No longer supported.", macos(10.9, 10.11)) API_UNAVAILABLE(tvos, watchos) MKPinAnnotationColor : NSUInteger {
    MKPinAnnotationColorRed = 0,
    MKPinAnnotationColorGreen,
    MKPinAnnotationColorPurple
};

API_DEPRECATED("No longer supported.", macos(10.9, 13.0), ios(3.0, 16.0), tvos(9.2, 16.0)) API_UNAVAILABLE(watchos)
@interface MKPinAnnotationView : MKAnnotationView
+ (nonnull NSColor *)redPinColor API_AVAILABLE(macos(10.11));
+ (nonnull NSColor *)greenPinColor API_AVAILABLE(macos(10.11));
+ (nonnull NSColor *)purplePinColor API_AVAILABLE(macos(10.11));
@property (atomic, strong, null_resettable) NSColor *pinTintColor API_AVAILABLE(macos(10.11));
@property (nonatomic) BOOL animatesDrop;
@property (nonatomic) MKPinAnnotationColor pinColor API_DEPRECATED("No longer supported.", macos(10.9, 10.11)) API_UNAVAILABLE(tvos);
@end

#ifdef __cplusplus
}
#endif
