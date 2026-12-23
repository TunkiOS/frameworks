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

/// What the user does.
enum __attribute__((swift_private)) CLLiveUpdateConfiguration : NSInteger {
    /// Anything.
    CLLiveUpdateConfigurationDefault = 0,
    /// They drive a car to somewhere.
    CLLiveUpdateConfigurationAutomotiveNavigation,
    /// They go somewhere, but not by car.
    CLLiveUpdateConfigurationOtherNavigation,
    /// They walk or run.
    CLLiveUpdateConfigurationFitness,
    /// They fly.
    CLLiveUpdateConfigurationAirborne,
    /// They are on a ship.
    CLLiveUpdateConfigurationMaritime API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0), visionos(27.0))
};

/// Where the device is, or why that isn't known.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private))
@interface CLUpdate : NSObject
/// The user doesn't let the program know where they are.
@property (readonly, nonatomic) BOOL authorizationDenied API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// The user lets no program know where they are.
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// The user can't allow it.
@property (readonly, nonatomic) BOOL authorizationRestricted API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// Whether it doesn't move, under an older name.
@property (readonly) BOOL isStationary API_DEPRECATED("No longer supported.", ios(17.0, 17.0), macos(14.0, 14.0), tvos(17.0, 17.0));
/// Whether it doesn't move. There are no more updates until it does.
@property (readonly) BOOL stationary API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// The program isn't being used, and may only know it then.
@property (readonly, nonatomic) BOOL insufficientlyInUse API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// It can't be found now.
@property (readonly, nonatomic) BOOL locationUnavailable API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// The user only lets the program know roughly.
@property (readonly, nonatomic) BOOL accuracyLimited API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), watchos(11.0));
/// The program needs a service session first.
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user is being asked.
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// Where it is, or nil.
@property (readonly, nonatomic) CLLocation * _Nullable location API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0), visionos(1.0));
@end

/// Tells where the device is, by calling a handler.
__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private))
@interface CLLocationUpdater : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
/// Makes one.
+ (nullable instancetype)liveUpdaterWithQueue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0)) __attribute__((swift_private));
/// Makes one for what the user does.
+ (nullable instancetype)liveUpdaterWithConfiguration:(CLLiveUpdateConfiguration)configuration queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0)) __attribute__((swift_private));
/// Starts, or goes on.
- (void)resume API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0));
/// Stops for now.
- (void)pause API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0), visionos(1.0));
/// Ends it.
- (void)invalidate API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
