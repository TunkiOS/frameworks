#pragma once
#include <os/availability.h>
#import <MapKit/MKAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Several things in one place.
__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos)
@interface MKClusterAnnotation : NSObject <MKAnnotation>
/// The title.
@property (copy, nonatomic, nullable) NSString *title;
/// A second title.
@property (copy, nonatomic, nullable) NSString *subtitle;
/// The things.
@property (readonly, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull memberAnnotations;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one of some things.
- (nonnull instancetype)initWithMemberAnnotations:(nonnull NSArray<id<MKAnnotation>> *)memberAnnotations __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
