#pragma once
#include <os/availability.h>
#import <MapKit/MKOverlay.h>
#import <MapKit/MKPolyline.h>
#import <MapKit/MKShape.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Several lines as one shape.
API_AVAILABLE(ios(13.0), tvos(13.0), macos(10.15), watchos(6.0))
@interface MKMultiPolyline : MKShape <MKOverlay>
/// Makes one.
- (nonnull instancetype)initWithPolylines:(nonnull NSArray<MKPolyline *> *)polylines __attribute__((objc_designated_initializer));
/// The lines.
@property (readonly, copy, nonatomic) NSArray<MKPolyline *> * _Nonnull polylines;
@end

#ifdef __cplusplus
}
#endif
