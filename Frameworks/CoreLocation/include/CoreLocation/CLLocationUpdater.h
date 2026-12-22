#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>

@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

struct CLLocationCoordinate2D;
enum __attribute__((enum_extensibility(open))) CLLiveUpdateConfiguration : NSInteger;
typedef enum CLLiveUpdateConfiguration CLLiveUpdateConfiguration API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));

enum __attribute__((swift_private)) CLLiveUpdateConfiguration : NSInteger {
    CLLiveUpdateConfigurationDefault = 0,
    CLLiveUpdateConfigurationAutomotiveNavigation,
    CLLiveUpdateConfigurationOtherNavigation,
    CLLiveUpdateConfigurationFitness,
    CLLiveUpdateConfigurationAirborne,
    CLLiveUpdateConfigurationMaritime API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0), visionos(27.0))
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private))
@interface CLUpdate : NSObject
@property (readonly, nonatomic) BOOL authorizationDenied API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL authorizationRestricted API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly) BOOL isStationary API_DEPRECATED("No longer supported.", ios(17.0, 17.0), macos(14.0, 14.0), tvos(17.0, 17.0));
@property (readonly) BOOL stationary API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL insufficientlyInUse API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL locationUnavailable API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL accuracyLimited API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) CLLocation * _Nullable location API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0), visionos(1.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private))
@interface CLLocationUpdater : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable instancetype)liveUpdaterWithQueue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0)) __attribute__((swift_private));
+ (nullable instancetype)liveUpdaterWithConfiguration:(CLLiveUpdateConfiguration)configuration queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0)) __attribute__((swift_private));
- (void)resume API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0));
- (void)pause API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0));
- (void)invalidate API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
