#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLLocation.h>
#import <CoreLocation/CLRegion.h>
#import <CoreLocation/CLLocationUpdater.h>
#import <CoreLocation/CLMonitor.h>
#import <CoreLocation/CLMonitoringEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLDeviceOrientation : int;
typedef enum CLDeviceOrientation CLDeviceOrientation;

/// How a device is held.
enum CLDeviceOrientation : int {
    /// It isn't known.
    CLDeviceOrientationUnknown = 0,
    /// Upright.
    CLDeviceOrientationPortrait,
    /// Upside down.
    CLDeviceOrientationPortraitUpsideDown,
    /// On its side, with the bottom to the right.
    CLDeviceOrientationLandscapeLeft,
    /// On its side, with the bottom to the left.
    CLDeviceOrientationLandscapeRight,
    /// Lying on its back.
    CLDeviceOrientationFaceUp,
    /// Lying on its face.
    CLDeviceOrientationFaceDown
};
enum __attribute__((enum_extensibility(open))) CLAuthorizationStatus : int;
typedef enum CLAuthorizationStatus CLAuthorizationStatus;

/// Whether the program may know where the user is.
enum CLAuthorizationStatus : int {
    /// They haven't been asked.
    kCLAuthorizationStatusNotDetermined = 0,
    /// They can't allow it.
    kCLAuthorizationStatusRestricted,
    /// They said no.
    kCLAuthorizationStatusDenied,
    /// At any time.
    kCLAuthorizationStatusAuthorizedAlways API_AVAILABLE(macos(10.12), ios(8.0)) API_UNAVAILABLE(visionos),
    /// While it is being used.
    kCLAuthorizationStatusAuthorizedWhenInUse API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos),
    /// At any time, under an older name.
    kCLAuthorizationStatusAuthorized API_AVAILABLE(macos(10.6)) API_DEPRECATED("No longer supported.", ios(2.0, 8.0)) API_UNAVAILABLE(watchos, tvos, visionos) = kCLAuthorizationStatusAuthorizedAlways
};
enum __attribute__((enum_extensibility(open))) CLAccuracyAuthorization : NSInteger;
typedef enum CLAccuracyAuthorization CLAccuracyAuthorization;

/// How exactly the program may know it.
enum CLAccuracyAuthorization : NSInteger {
    /// As exactly as possible.
    CLAccuracyAuthorizationFullAccuracy,
    /// Only roughly.
    CLAccuracyAuthorizationReducedAccuracy
};
enum __attribute__((enum_extensibility(open))) CLActivityType : NSInteger;
typedef enum CLActivityType CLActivityType;

/// What the user does.
enum CLActivityType : NSInteger {
    /// Something else.
    CLActivityTypeOther = 1,
    /// They drive a car to somewhere.
    CLActivityTypeAutomotiveNavigation,
    /// They walk or run.
    CLActivityTypeFitness,
    /// They go somewhere, but not by car.
    CLActivityTypeOtherNavigation,
    /// They fly.
    CLActivityTypeAirborne API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0)),
    /// They are on a ship.
    CLActivityTypeMaritime API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), watchos(27.0), visionos(27.0))
};
@class CLLocation;
@class CLHeading;
@class CLBeaconRegion;
@class CLBeaconIdentityConstraint;
@class CLMonitorConfiguration;
@class CLBackgroundActivitySession;
@protocol CLLocationManagerDelegate;
@protocol CLBodyIdentifiable;

/// Finds where the device is.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6), ios(2.0))
@interface CLLocationManager : NSObject {
@private
    id _internal;
}
/// Whether the user lets any program know it.
+ (BOOL)locationServicesEnabled API_AVAILABLE(ios(4.0), macos(10.7));
/// Whether there is a compass.
+ (BOOL)headingAvailable API_AVAILABLE(ios(4.0), macos(10.7), watchos(2.0)) API_UNAVAILABLE(tvos);
/// Whether it can tell of long ways only.
+ (BOOL)significantLocationChangeMonitoringAvailable API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos);
/// Whether regions of a class can be watched.
+ (BOOL)isMonitoringAvailableForClass:(nonnull Class)regionClass API_AVAILABLE(ios(7.0), macos(10.10)) API_UNAVAILABLE(watchos, tvos);
/// Whether beacons can be looked for.
+ (BOOL)isRangingAvailable API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos);
/// Whether the program may know where the user is.
@property (readonly, nonatomic) CLAuthorizationStatus authorizationStatus API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Whether the program may know where the user is, the older way.
+ (CLAuthorizationStatus)authorizationStatus API_DEPRECATED("No longer supported.", ios(4.2, 14.0), macos(10.7, 11.0), watchos(1.0, 7.0), tvos(9.0, 14.0));
/// How exactly it may know.
@property (readonly, nonatomic) CLAccuracyAuthorization accuracyAuthorization API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
/// Whether its widgets may know.
@property (readonly, getter=isAuthorizedForWidgetUpdates, nonatomic) BOOL authorizedForWidgetUpdates API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
/// Is told of everything.
@property (nonatomic, weak, nullable) id<CLLocationManagerDelegate> delegate;
/// What the user does.
@property (assign, nonatomic) CLActivityType activityType API_AVAILABLE(ios(6.0), macos(10.15), watchos(4.0)) API_UNAVAILABLE(tvos);
/// How many meters the device has to move before the program is told.
@property (assign, nonatomic) CLLocationDistance distanceFilter;
/// How exact it should be, in meters.
@property (assign, nonatomic) CLLocationAccuracy desiredAccuracy;
/// Whether to stop while the user doesn't move.
@property (assign, nonatomic) BOOL pausesLocationUpdatesAutomatically API_AVAILABLE(ios(6.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
/// Whether to go on while the program isn't in front.
@property (assign, nonatomic) BOOL allowsBackgroundLocationUpdates API_AVAILABLE(ios(9.0), macos(10.15), watchos(4.0)) API_UNAVAILABLE(tvos, visionos);
/// The last place that was found, or nil.
@property (readonly, copy, nonatomic, nullable) CLLocation *location;
/// How many degrees the device has to turn before the program is told.
@property (assign, nonatomic) CLLocationDegrees headingFilter API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// How the device is held.
@property (assign, nonatomic) CLDeviceOrientation headingOrientation API_DEPRECATED("No longer supported.", ios(4.0, 27.0), macos(10.15, 27.0), watchos(2.0, 27.0)) API_UNAVAILABLE(tvos, visionos);
/// The last direction that was found, or nil.
@property (readonly, copy, nonatomic, nullable) CLHeading *heading API_AVAILABLE(ios(4.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// How large a region can be, in meters.
@property (readonly, nonatomic) CLLocationDistance maximumRegionMonitoringDistance API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The regions that are watched.
@property (readonly, copy, nonatomic) NSSet<__kindof CLRegion *> * _Nonnull monitoredRegions API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The regions whose beacons are looked for, the older way.
@property (readonly, copy, nonatomic) NSSet<__kindof CLRegion *> * _Nonnull rangedRegions API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macCatalyst(14.0, 14.0), macos(10.15, 10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// The beacons that are looked for.
@property (readonly, copy, nonatomic) NSSet<CLBeaconIdentityConstraint *> * _Nonnull rangedBeaconConstraints API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Asks the user to allow it while the program is being used.
- (void)requestWhenInUseAuthorization API_AVAILABLE(ios(8.0), macos(10.15));
/// Asks the user to allow it at any time.
- (void)requestAlwaysAuthorization API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(tvos, visionos);
/// Asks the user to allow exact places for now, and calls a handler.
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey completion:(void (^ _Nullable)(NSError * _Nullable))completion API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
/// Asks the user to allow exact places for now.
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
/// Starts to tell where the device is.
- (void)startUpdatingLocation API_AVAILABLE(watchos(3.0)) API_UNAVAILABLE(tvos);
/// Stops telling where the device is.
- (void)stopUpdatingLocation;
/// Tells once where the device is.
- (void)requestLocation API_AVAILABLE(ios(9.0), macos(10.14));
/// Starts to tell which way the device points.
- (void)startUpdatingHeading API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// Puts the view for setting up the compass away.
- (void)dismissHeadingCalibrationDisplay API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// Starts to tell of long ways only, which takes little power.
- (void)startMonitoringSignificantLocationChanges API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Stops telling of long ways.
- (void)stopMonitoringSignificantLocationChanges API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Stops watching a region.
- (void)stopMonitoringForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Starts to watch a region.
- (void)startMonitoringForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Tells once whether the device is in a region.
- (void)requestStateForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Starts to look for the beacons of a region, the older way.
- (void)startRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(11.0, 11.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Stops looking for the beacons of a region, the older way.
- (void)stopRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(11.0, 11.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Starts to look for beacons.
- (void)startRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Stops looking for beacons.
- (void)stopRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Lets places be kept for some meters or seconds, and told all at once.
- (void)allowDeferredLocationUpdatesUntilTraveled:(CLLocationDistance)distance timeout:(NSTimeInterval)timeout API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Has places told at once again.
- (void)disallowDeferredLocationUpdates API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Whether places can be kept for later.
+ (BOOL)deferredLocationUpdatesAvailable API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.9, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Asks for earlier places.
- (void)requestHistoricalLocationsWithPurposeKey:(nonnull NSString *)purposeKey sampleCount:(NSInteger)sampleCount completionHandler:(nonnull void (^)(NSArray<CLLocation *> * _Nonnull __strong, NSError * _Nullable))handler API_AVAILABLE(watchos(9.0)) API_UNAVAILABLE(ios, macos, tvos) __attribute__((swift_name("requestHistoricalLocations(purposeKey:sampleCount:completionHandler:)"))) __attribute__((swift_async_name("historicalLocations(purposeKey:sampleCount:)")));
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
/// What only some systems have.
@interface CLLocationManager (Later)
/// Starts to let a server ask for the location. The handler gets the token for that.
- (void)startMonitoringLocationPushesWithCompletion:(void (^ _Nullable)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos);
/// Stops letting a server ask.
- (void)stopMonitoringLocationPushes API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos);
/// Whether the system shows that the location is used while the program isn't in front.
@property (assign, nonatomic) BOOL showsBackgroundLocationIndicator API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
/// Whose direction is meant.
@property (retain, nonatomic, nullable) id<CLBodyIdentifiable> headingBody API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0)) API_UNAVAILABLE(tvos, visionos);
/// Stops telling which way the device points.
- (void)stopUpdatingHeading API_AVAILABLE(ios(3.0), watchos(2.0)) API_UNAVAILABLE(tvos, macos, visionos);
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
/// Older ways.
@interface CLLocationManager (Earlier)
/// Whether regions can be watched.
+ (BOOL)regionMonitoringAvailable API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(watchos, tvos);
/// Whether the user lets regions be watched.
+ (BOOL)regionMonitoringEnabled API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macos(10.8, 10.10)) API_UNAVAILABLE(watchos, tvos);
/// Whether the user lets any program know where they are.
@property (readonly, nonatomic) BOOL locationServicesEnabled API_DEPRECATED("No longer supported.", ios(2.0, 4.0), macos(10.15, 10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
/// What to tell the user when they are asked.
@property (copy, nonatomic, nullable) NSString *purpose API_DEPRECATED("No longer supported.", ios(3.2, 6.0), macos(10.7, 11.0)) API_UNAVAILABLE(tvos, watchos, visionos);
/// Whether there is a compass.
@property (readonly, nonatomic) BOOL headingAvailable API_DEPRECATED("No longer supported.", ios(3.0, 4.0), macos(10.15, 10.15), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
/// Starts to watch a region, as exactly as some meters.
- (void)startMonitoringForRegion:(nonnull CLRegion *)region desiredAccuracy:(CLLocationAccuracy)accuracy API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
