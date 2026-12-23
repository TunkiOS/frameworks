#pragma once
#include <os/availability.h>
#import <MapKit/MKFoundation.h>
#import <MapKit/MKAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A shape with a title. The subclasses are the kinds.
API_AVAILABLE(macos(10.9), ios(4.0), tvos(9.2), watchos(1.0))
@interface MKShape : NSObject <MKAnnotation>
/// The title.
@property (copy, nonatomic, nullable) NSString *title;
/// A second title.
@property (copy, nonatomic, nullable) NSString *subtitle;
@end

#ifdef __cplusplus
}
#endif
