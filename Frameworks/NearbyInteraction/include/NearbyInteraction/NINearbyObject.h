#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIExport.h>
#import <simd/simd.h>

@class NIDiscoveryToken;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default"))) extern float NINearbyObjectDistanceNotAvailable NS_SWIFT_UNAVAILABLE("Not available in Swift.");
API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default"))) extern simd_float3 NINearbyObjectDirectionNotAvailable NS_SWIFT_UNAVAILABLE("Not available in Swift.");
API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default"))) extern float NINearbyObjectAngleNotAvailable NS_SWIFT_UNAVAILABLE("Not available in Swift.");
enum __attribute__((enum_extensibility(open))) NINearbyObjectVerticalDirectionEstimate : NSInteger;
typedef enum NINearbyObjectVerticalDirectionEstimate NINearbyObjectVerticalDirectionEstimate API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);

enum __attribute__((swift_name("NINearbyObject.VerticalDirectionEstimate"))) NINearbyObjectVerticalDirectionEstimate : NSInteger {
    NINearbyObjectVerticalDirectionEstimateUnknown = 0,
    NINearbyObjectVerticalDirectionEstimateSame = 1,
    NINearbyObjectVerticalDirectionEstimateAbove = 2,
    NINearbyObjectVerticalDirectionEstimateBelow = 3,
    NINearbyObjectVerticalDirectionEstimateAboveOrBelow = 4
};
enum __attribute__((enum_extensibility(open))) NIMotionActivityState : NSInteger;
typedef enum NIMotionActivityState NIMotionActivityState API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(watchos, tvos, macos);

enum NIMotionActivityState : NSInteger {
    NIMotionActivityStateUnknown = 0,
    NIMotionActivityStateStationary = 1,
    NIMotionActivityStateMoving = 2
};

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NINearbyObject : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NIDiscoveryToken * _Nonnull discoveryToken;
@property (readonly, nonatomic) float distance __attribute__((swift_private));
@property (readonly, nonatomic) simd_float3 direction __attribute__((swift_private));
@property (readonly, nonatomic) NINearbyObjectVerticalDirectionEstimate verticalDirectionEstimate API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, nonatomic) float horizontalAngle __attribute__((swift_private)) API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
