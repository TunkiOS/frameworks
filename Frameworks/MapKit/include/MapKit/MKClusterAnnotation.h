#pragma once
#include <os/availability.h>
#import <MapKit/MKAnnotation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), tvos(11.0)) API_UNAVAILABLE(watchos)
@interface MKClusterAnnotation : NSObject <MKAnnotation>
@property (copy, nonatomic, nullable) NSString *title;
@property (copy, nonatomic, nullable) NSString *subtitle;
@property (readonly, nonatomic) NSArray<id<MKAnnotation>> * _Nonnull memberAnnotations;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithMemberAnnotations:(nonnull NSArray<id<MKAnnotation>> *)memberAnnotations __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
