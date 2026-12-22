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

enum CLDeviceOrientation : int {
    CLDeviceOrientationUnknown = 0,
    CLDeviceOrientationPortrait,
    CLDeviceOrientationPortraitUpsideDown,
    CLDeviceOrientationLandscapeLeft,
    CLDeviceOrientationLandscapeRight,
    CLDeviceOrientationFaceUp,
    CLDeviceOrientationFaceDown
};
enum __attribute__((enum_extensibility(open))) CLAuthorizationStatus : int;
typedef enum CLAuthorizationStatus CLAuthorizationStatus;

enum CLAuthorizationStatus : int {
    kCLAuthorizationStatusNotDetermined = 0,
    kCLAuthorizationStatusRestricted,
    kCLAuthorizationStatusDenied,
    kCLAuthorizationStatusAuthorizedAlways API_AVAILABLE(macos(10.12), ios(8.0)) API_UNAVAILABLE(visionos),
    kCLAuthorizationStatusAuthorizedWhenInUse API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos),
    kCLAuthorizationStatusAuthorized API_AVAILABLE(macos(10.6)) API_DEPRECATED("No longer supported.", ios(2.0, 8.0)) API_UNAVAILABLE(watchos, tvos, visionos) = kCLAuthorizationStatusAuthorizedAlways
};
enum __attribute__((enum_extensibility(open))) CLAccuracyAuthorization : NSInteger;
typedef enum CLAccuracyAuthorization CLAccuracyAuthorization;

enum CLAccuracyAuthorization : NSInteger {
    CLAccuracyAuthorizationFullAccuracy,
    CLAccuracyAuthorizationReducedAccuracy
};
enum __attribute__((enum_extensibility(open))) CLActivityType : NSInteger;
typedef enum CLActivityType CLActivityType;

enum CLActivityType : NSInteger {
    CLActivityTypeOther = 1,
    CLActivityTypeAutomotiveNavigation,
    CLActivityTypeFitness,
    CLActivityTypeOtherNavigation,
    CLActivityTypeAirborne API_AVAILABLE(ios(12.0), macos(10.14), tvos(12.0), watchos(5.0)),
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

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.6), ios(2.0))
@interface CLLocationManager : NSObject {
@private
    id _internal;
}
+ (BOOL)locationServicesEnabled API_AVAILABLE(ios(4.0), macos(10.7));
+ (BOOL)headingAvailable API_AVAILABLE(ios(4.0), macos(10.7), watchos(2.0)) API_UNAVAILABLE(tvos);
+ (BOOL)significantLocationChangeMonitoringAvailable API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos);
+ (BOOL)isMonitoringAvailableForClass:(nonnull Class)regionClass API_AVAILABLE(ios(7.0), macos(10.10)) API_UNAVAILABLE(watchos, tvos);
+ (BOOL)isRangingAvailable API_AVAILABLE(ios(7.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, nonatomic) CLAuthorizationStatus authorizationStatus API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
+ (CLAuthorizationStatus)authorizationStatus API_DEPRECATED("No longer supported.", ios(4.2, 14.0), macos(10.7, 11.0), watchos(1.0, 7.0), tvos(9.0, 14.0));
@property (readonly, nonatomic) CLAccuracyAuthorization accuracyAuthorization API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0), watchos(7.0));
@property (readonly, getter=isAuthorizedForWidgetUpdates, nonatomic) BOOL authorizedForWidgetUpdates API_AVAILABLE(ios(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, weak, nullable) id<CLLocationManagerDelegate> delegate;
@property (assign, nonatomic) CLActivityType activityType API_AVAILABLE(ios(6.0), macos(10.15), watchos(4.0)) API_UNAVAILABLE(tvos);
@property (assign, nonatomic) CLLocationDistance distanceFilter;
@property (assign, nonatomic) CLLocationAccuracy desiredAccuracy;
@property (assign, nonatomic) BOOL pausesLocationUpdatesAutomatically API_AVAILABLE(ios(6.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos);
@property (assign, nonatomic) BOOL allowsBackgroundLocationUpdates API_AVAILABLE(ios(9.0), macos(10.15), watchos(4.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, copy, nonatomic, nullable) CLLocation *location;
@property (assign, nonatomic) CLLocationDegrees headingFilter API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
@property (assign, nonatomic) CLDeviceOrientation headingOrientation API_DEPRECATED("No longer supported.", ios(4.0, 27.0), macos(10.15, 27.0), watchos(2.0, 27.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, copy, nonatomic, nullable) CLHeading *heading API_AVAILABLE(ios(4.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
@property (readonly, nonatomic) CLLocationDistance maximumRegionMonitoringDistance API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSSet<__kindof CLRegion *> * _Nonnull monitoredRegions API_AVAILABLE(ios(4.0), macos(10.8)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSSet<__kindof CLRegion *> * _Nonnull rangedRegions API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macCatalyst(14.0, 14.0), macos(10.15, 10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, copy, nonatomic) NSSet<CLBeaconIdentityConstraint *> * _Nonnull rangedBeaconConstraints API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
- (void)requestWhenInUseAuthorization API_AVAILABLE(ios(8.0), macos(10.15));
- (void)requestAlwaysAuthorization API_AVAILABLE(ios(8.0), macos(10.15)) API_UNAVAILABLE(tvos, visionos);
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey completion:(void (^ _Nullable)(NSError * _Nullable))completion API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0), tvos(14.0));
- (void)startUpdatingLocation API_AVAILABLE(watchos(3.0)) API_UNAVAILABLE(tvos);
- (void)stopUpdatingLocation;
- (void)requestLocation API_AVAILABLE(ios(9.0), macos(10.14));
- (void)startUpdatingHeading API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
- (void)dismissHeadingCalibrationDisplay API_AVAILABLE(ios(3.0), macos(10.15), watchos(2.0)) API_UNAVAILABLE(tvos, visionos);
- (void)startMonitoringSignificantLocationChanges API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)stopMonitoringSignificantLocationChanges API_AVAILABLE(ios(4.0), macos(10.7)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)stopMonitoringForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)startMonitoringForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)requestStateForRegion:(nonnull CLRegion *)region API_DEPRECATED("No longer supported.", ios(5.0, 100000), macos(10.8, 100000)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)startRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(11.0, 11.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)stopRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region API_DEPRECATED("No longer supported.", ios(7.0, 13.0), macos(11.0, 11.0), macCatalyst(14.0, 14.0)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)startRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)stopRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint API_AVAILABLE(ios(13.0), macos(10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)allowDeferredLocationUpdatesUntilTraveled:(CLLocationDistance)distance timeout:(NSTimeInterval)timeout API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)disallowDeferredLocationUpdates API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
+ (BOOL)deferredLocationUpdatesAvailable API_DEPRECATED("No longer supported.", ios(6.0, 13.0), macos(10.9, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
- (void)requestHistoricalLocationsWithPurposeKey:(nonnull NSString *)purposeKey sampleCount:(NSInteger)sampleCount completionHandler:(nonnull void (^)(NSArray<CLLocation *> * _Nonnull __strong, NSError * _Nullable))handler API_AVAILABLE(watchos(9.0)) API_UNAVAILABLE(ios, macos, tvos) __attribute__((swift_name("requestHistoricalLocations(purposeKey:sampleCount:completionHandler:)"))) __attribute__((swift_async_name("historicalLocations(purposeKey:sampleCount:)")));
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
@interface CLLocationManager (Later)
- (void)startMonitoringLocationPushesWithCompletion:(void (^ _Nullable)(NSData * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos);
- (void)stopMonitoringLocationPushes API_AVAILABLE(ios(15.0)) API_UNAVAILABLE(macos, macCatalyst, tvos, watchos, visionos);
@property (assign, nonatomic) BOOL showsBackgroundLocationIndicator API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (retain, nonatomic, nullable) id<CLBodyIdentifiable> headingBody API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0)) API_UNAVAILABLE(tvos, visionos);
- (void)stopUpdatingHeading API_AVAILABLE(ios(3.0), watchos(2.0)) API_UNAVAILABLE(tvos, macos, visionos);
@end

// Implemented in Objective-C, so declared apart from what Swift implements.
@interface CLLocationManager (Earlier)
+ (BOOL)regionMonitoringAvailable API_DEPRECATED("No longer supported.", ios(4.0, 7.0), macos(10.8, 10.10)) API_UNAVAILABLE(watchos, tvos);
+ (BOOL)regionMonitoringEnabled API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macos(10.8, 10.10)) API_UNAVAILABLE(watchos, tvos);
@property (readonly, nonatomic) BOOL locationServicesEnabled API_DEPRECATED("No longer supported.", ios(2.0, 4.0), macos(10.15, 10.15)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (copy, nonatomic, nullable) NSString *purpose API_DEPRECATED("No longer supported.", ios(3.2, 6.0), macos(10.7, 11.0)) API_UNAVAILABLE(tvos, watchos, visionos);
@property (readonly, nonatomic) BOOL headingAvailable API_DEPRECATED("No longer supported.", ios(3.0, 4.0), macos(10.15, 10.15), visionos(1.0, 1.0)) API_UNAVAILABLE(tvos, watchos);
- (void)startMonitoringForRegion:(nonnull CLRegion *)region desiredAccuracy:(CLLocationAccuracy)accuracy API_DEPRECATED("No longer supported.", ios(4.0, 6.0), macos(10.15, 10.15)) API_UNAVAILABLE(watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
