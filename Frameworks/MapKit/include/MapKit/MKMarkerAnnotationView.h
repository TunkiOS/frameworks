#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>
#import <MapKit/MKTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A view that looks like a balloon.
API_AVAILABLE(ios(11.0), tvos(11.0), macos(11.0)) API_UNAVAILABLE(watchos)
@interface MKMarkerAnnotationView : MKAnnotationView
/// When the title is shown.
@property (nonatomic) MKFeatureVisibility titleVisibility;
/// When the second title is shown.
@property (nonatomic) MKFeatureVisibility subtitleVisibility;
/// The color of the balloon.
@property (copy, nonatomic, nullable) _MKColor *markerTintColor;
/// The color of what is in it.
@property (copy, nonatomic, nullable) _MKColor *glyphTintColor;
/// The text in it.
@property (copy, nonatomic, nullable) NSString *glyphText;
/// The image in it.
@property (copy, nonatomic, nullable) _MKImage *glyphImage;
/// The image in it when it is selected.
@property (copy, nonatomic, nullable) _MKImage *selectedGlyphImage;
/// Whether it moves when it comes.
@property (nonatomic) BOOL animatesWhenAdded;
@end

#ifdef __cplusplus
}
#endif
