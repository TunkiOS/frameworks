#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLLocationManager.h>
#import <CoreLocation/CLRegion.h>
#import <CoreLocation/CLVisit.h>

@class CLLocation;
@class CLHeading;
@class CLBeacon;
@class CLVisit;

/// Is told where the device is.
@protocol CLLocationManagerDelegate <NSObject>
@optional
/// The device is elsewhere, the older way.
- (void)locationManager:(nonnull CLLocationManager *)manager didUpdateToLocation:(nonnull CLLocation *)newLocation fromLocation:(nonnull CLLocation *)oldLocation API_AVAILABLE(macos(10.6)) API_DEPRECATED("No longer supported.", ios(2.0, 6.0)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The device is elsewhere. The last place is the newest.
- (void)locationManager:(nonnull CLLocationManager *)manager didUpdateLocations:(nonnull NSArray<CLLocation *> *)locations API_AVAILABLE(ios(6.0), macos(10.9));
/// The device points another way.
- (void)locationManager:(nonnull CLLocationManager *)manager didUpdateHeading:(nonnull CLHeading *)newHeading API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// Whether to show the view for setting up the compass.
- (BOOL)locationManagerShouldDisplayHeadingCalibration:(nonnull CLLocationManager *)manager API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
/// Whether the device is in a region is known.
- (void)locationManager:(nonnull CLLocationManager *)manager didDetermineState:(CLRegionState)state forRegion:(nonnull CLRegion *)region API_AVAILABLE(ios(7.0), macos(10.10)) API_UNAVAILABLE(watchos, tvos, visionos);
/// These beacons of a region are near, the older way.
- (void)locationManager:(nonnull CLLocationManager *)manager didRangeBeacons:(nonnull NSArray<CLBeacon *> *)beacons inRegion:(nonnull CLBeaconRegion *)region API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The beacons of a region can't be looked for, the older way.
- (void)locationManager:(nonnull CLLocationManager *)manager rangingBeaconsDidFailForRegion:(nonnull CLBeaconRegion *)region withError:(nonnull NSError *)error API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// These beacons are near.
- (void)locationManager:(nonnull CLLocationManager *)manager didRangeBeacons:(nonnull NSArray<CLBeacon *> *)beacons satisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)beaconConstraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// Beacons can't be looked for.
- (void)locationManager:(nonnull CLLocationManager *)manager didFailRangingBeaconsForConstraint:(nonnull CLBeaconIdentityConstraint *)beaconConstraint error:(nonnull NSError *)error API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The device has come into a region.
- (void)locationManager:(nonnull CLLocationManager *)manager didEnterRegion:(nonnull CLRegion *)region API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The device has left a region.
- (void)locationManager:(nonnull CLLocationManager *)manager didExitRegion:(nonnull CLRegion *)region API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The place can't be found.
- (void)locationManager:(nonnull CLLocationManager *)manager didFailWithError:(nonnull NSError *)error;
/// A region can't be watched.
- (void)locationManager:(nonnull CLLocationManager *)manager monitoringDidFailForRegion:(nullable CLRegion *)region withError:(nonnull NSError *)error API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(watchos, tvos, visionos);
/// The user has allowed it, or no longer, the older way.
- (void)locationManager:(nonnull CLLocationManager *)manager didChangeAuthorizationStatus:(CLAuthorizationStatus)status API_DEPRECATED("No longer supported.", ios(4.2, 14.0), macos(10.7, 11.0), watchos(1.0, 7.0), tvos(9.0, 14.0)) API_UNAVAILABLE(visionos);
/// The user has allowed it, or no longer. It is called at the start too.
- (void)locationManagerDidChangeAuthorization:(nonnull CLLocationManager *)manager API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
/// A region is being watched.
- (void)locationManager:(nonnull CLLocationManager *)manager didStartMonitoringForRegion:(nonnull CLRegion *)region API_AVAILABLE(ios(5.0), macos(10.8)) API_UNAVAILABLE(watchos, tvos, visionos);
/// It has stopped, because the user doesn't move.
- (void)locationManagerDidPauseLocationUpdates:(nonnull CLLocationManager *)manager API_AVAILABLE(ios(6.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos);
/// It goes on.
- (void)locationManagerDidResumeLocationUpdates:(nonnull CLLocationManager *)manager API_AVAILABLE(ios(6.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos);
/// Places are no longer kept for later.
- (void)locationManager:(nonnull CLLocationManager *)manager didFinishDeferredUpdatesWithError:(nullable NSError *)error API_AVAILABLE(ios(6.0), macos(10.9)) API_UNAVAILABLE(watchos, tvos);
/// The user has come to a place to stay, or has left one.
- (void)locationManager:(nonnull CLLocationManager *)manager didVisit:(nonnull CLVisit *)visit API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end
