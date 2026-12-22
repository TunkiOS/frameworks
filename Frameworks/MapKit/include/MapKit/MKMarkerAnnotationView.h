#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotationView.h>
#import <MapKit/MKTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(11.0), tvos(11.0), macos(11.0)) API_UNAVAILABLE(watchos)
@interface MKMarkerAnnotationView : MKAnnotationView
@property (nonatomic) MKFeatureVisibility titleVisibility;
@property (nonatomic) MKFeatureVisibility subtitleVisibility;
@property (copy, nonatomic, nullable) NSColor *markerTintColor;
@property (copy, nonatomic, nullable) NSColor *glyphTintColor;
@property (copy, nonatomic, nullable) NSString *glyphText;
@property (copy, nonatomic, nullable) NSImage *glyphImage;
@property (copy, nonatomic, nullable) NSImage *selectedGlyphImage;
@property (nonatomic) BOOL animatesWhenAdded;
@end

#ifdef __cplusplus
}
#endif
