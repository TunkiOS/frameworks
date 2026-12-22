// Placeholder bodies for what CoreLocation declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreLocation/CoreLocation.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"_LocationEssentials\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreLocation: %s is not implemented\n", name);
    abort();
}


@implementation CLBeacon
- (NSDate *)timestamp { Stop(__func__); }
- (NSUUID *)UUID { Stop(__func__); }
- (NSUUID *)proximityUUID { Stop(__func__); }
- (NSNumber *)major { Stop(__func__); }
- (NSNumber *)minor { Stop(__func__); }
- (CLProximity)proximity { Stop(__func__); }
- (CLLocationAccuracy)accuracy { Stop(__func__); }
- (NSInteger)rssi { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLBeaconIdentityCondition
- (NSUUID *)UUID { Stop(__func__); }
- (NSNumber *)major { Stop(__func__); }
- (NSNumber *)minor { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor { Stop(__func__); }
@end

@implementation CLBeaconIdentityConstraint
@end

@implementation CLBeaconRegion
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithUUID:(nonnull NSUUID *)uuid major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithProximityUUID:(nonnull NSUUID *)proximityUUID major:(CLBeaconMajorValue)major minor:(CLBeaconMinorValue)minor identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull instancetype)initWithBeaconIdentityConstraint:(nonnull CLBeaconIdentityConstraint *)beaconIdentityConstraint identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nonnull NSMutableDictionary<NSString *,id> *)peripheralDataWithMeasuredPower:(nullable NSNumber *)measuredPower { Stop(__func__); }
- (CLBeaconIdentityConstraint *)beaconIdentityConstraint { Stop(__func__); }
- (NSUUID *)UUID { Stop(__func__); }
- (NSUUID *)proximityUUID { Stop(__func__); }
- (NSNumber *)major { Stop(__func__); }
- (NSNumber *)minor { Stop(__func__); }
- (BOOL)notifyEntryStateOnDisplay { Stop(__func__); }
- (void)setNotifyEntryStateOnDisplay:(BOOL)value { Stop(__func__); }
@end

@implementation CLCircularGeographicCondition
- (CLLocationCoordinate2D)center { Stop(__func__); }
- (CLLocationDistance)radius { Stop(__func__); }
- (nonnull instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius { Stop(__func__); }
@end

@implementation CLCircularRegion
- (nonnull instancetype)initWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (CLLocationCoordinate2D)center { Stop(__func__); }
- (CLLocationDistance)radius { Stop(__func__); }
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
@end

@implementation CLCondition
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation CLGeocoder
- (BOOL)isGeocoding { Stop(__func__); }
- (void)reverseGeocodeLocation:(nonnull CLLocation *)location completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)reverseGeocodeLocation:(nonnull CLLocation *)location preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)geocodeAddressDictionary:(nonnull NSDictionary *)addressDictionary completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)geocodeAddressString:(nonnull NSString *)addressString inRegion:(nullable CLRegion *)region completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)geocodeAddressString:(nonnull NSString *)addressString inRegion:(nullable CLRegion *)region preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)geocodeAddressString:(nonnull NSString *)addressString completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)cancelGeocode { Stop(__func__); }
- (void)geocodePostalAddress:(nonnull CNPostalAddress *)postalAddress completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
- (void)geocodePostalAddress:(nonnull CNPostalAddress *)postalAddress preferredLocale:(nullable NSLocale *)locale completionHandler:(nonnull CLGeocodeCompletionHandler)completionHandler { Stop(__func__); }
@end

@implementation CLHeading
- (CLLocationDirection)magneticHeading { Stop(__func__); }
- (CLLocationDirection)trueHeading { Stop(__func__); }
- (CLLocationDirection)headingAccuracy { Stop(__func__); }
- (CLHeadingComponentValue)x { Stop(__func__); }
- (CLHeadingComponentValue)y { Stop(__func__); }
- (CLHeadingComponentValue)z { Stop(__func__); }
- (NSDate *)timestamp { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLLocationManager
+ (BOOL)locationServicesEnabled { Stop(__func__); }
+ (BOOL)headingAvailable { Stop(__func__); }
+ (BOOL)significantLocationChangeMonitoringAvailable { Stop(__func__); }
+ (BOOL)isMonitoringAvailableForClass:(nonnull Class)regionClass { Stop(__func__); }
+ (BOOL)regionMonitoringAvailable { Stop(__func__); }
+ (BOOL)regionMonitoringEnabled { Stop(__func__); }
+ (BOOL)isRangingAvailable { Stop(__func__); }
- (CLAuthorizationStatus)authorizationStatus { Stop(__func__); }
+ (CLAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (CLAccuracyAuthorization)accuracyAuthorization { Stop(__func__); }
- (BOOL)isAuthorizedForWidgetUpdates { Stop(__func__); }
- (id<CLLocationManagerDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<CLLocationManagerDelegate>)value { Stop(__func__); }
- (BOOL)locationServicesEnabled { Stop(__func__); }
- (NSString *)purpose { Stop(__func__); }
- (void)setPurpose:(NSString *)value { Stop(__func__); }
- (CLActivityType)activityType { Stop(__func__); }
- (void)setActivityType:(CLActivityType)value { Stop(__func__); }
- (CLLocationDistance)distanceFilter { Stop(__func__); }
- (void)setDistanceFilter:(CLLocationDistance)value { Stop(__func__); }
- (CLLocationAccuracy)desiredAccuracy { Stop(__func__); }
- (void)setDesiredAccuracy:(CLLocationAccuracy)value { Stop(__func__); }
- (BOOL)pausesLocationUpdatesAutomatically { Stop(__func__); }
- (void)setPausesLocationUpdatesAutomatically:(BOOL)value { Stop(__func__); }
- (BOOL)allowsBackgroundLocationUpdates { Stop(__func__); }
- (void)setAllowsBackgroundLocationUpdates:(BOOL)value { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (BOOL)headingAvailable { Stop(__func__); }
- (CLLocationDegrees)headingFilter { Stop(__func__); }
- (void)setHeadingFilter:(CLLocationDegrees)value { Stop(__func__); }
- (CLDeviceOrientation)headingOrientation { Stop(__func__); }
- (void)setHeadingOrientation:(CLDeviceOrientation)value { Stop(__func__); }
- (id<CLBodyIdentifiable>)headingBody { Stop(__func__); }
- (void)setHeadingBody:(id<CLBodyIdentifiable>)value { Stop(__func__); }
- (CLHeading *)heading { Stop(__func__); }
- (CLLocationDistance)maximumRegionMonitoringDistance { Stop(__func__); }
- (NSSet<__kindof CLRegion *> *)monitoredRegions { Stop(__func__); }
- (NSSet<__kindof CLRegion *> *)rangedRegions { Stop(__func__); }
- (NSSet<CLBeaconIdentityConstraint *> *)rangedBeaconConstraints { Stop(__func__); }
- (void)requestWhenInUseAuthorization { Stop(__func__); }
- (void)requestAlwaysAuthorization { Stop(__func__); }
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey completion:(void (^ _Nullable)(NSError * _Nullable))completion { Stop(__func__); }
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(nonnull NSString *)purposeKey { Stop(__func__); }
- (void)startUpdatingLocation { Stop(__func__); }
- (void)stopUpdatingLocation { Stop(__func__); }
- (void)requestLocation { Stop(__func__); }
- (void)startUpdatingHeading { Stop(__func__); }
- (void)dismissHeadingCalibrationDisplay { Stop(__func__); }
- (void)startMonitoringSignificantLocationChanges { Stop(__func__); }
- (void)stopMonitoringSignificantLocationChanges { Stop(__func__); }
- (void)startMonitoringForRegion:(nonnull CLRegion *)region desiredAccuracy:(CLLocationAccuracy)accuracy { Stop(__func__); }
- (void)stopMonitoringForRegion:(nonnull CLRegion *)region { Stop(__func__); }
- (void)startMonitoringForRegion:(nonnull CLRegion *)region { Stop(__func__); }
- (void)requestStateForRegion:(nonnull CLRegion *)region { Stop(__func__); }
- (void)startRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region { Stop(__func__); }
- (void)stopRangingBeaconsInRegion:(nonnull CLBeaconRegion *)region { Stop(__func__); }
- (void)startRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint { Stop(__func__); }
- (void)stopRangingBeaconsSatisfyingConstraint:(nonnull CLBeaconIdentityConstraint *)constraint { Stop(__func__); }
- (void)allowDeferredLocationUpdatesUntilTraveled:(CLLocationDistance)distance timeout:(NSTimeInterval)timeout { Stop(__func__); }
- (void)disallowDeferredLocationUpdates { Stop(__func__); }
+ (BOOL)deferredLocationUpdatesAvailable { Stop(__func__); }
- (void)startMonitoringVisits { Stop(__func__); }
- (void)stopMonitoringVisits { Stop(__func__); }
@end

@implementation CLLocationUpdater
+ (nullable instancetype)liveUpdaterWithQueue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler { Stop(__func__); }
+ (nullable instancetype)liveUpdaterWithConfiguration:(CLLiveUpdateConfiguration)configuration queue:(nonnull dispatch_queue_t)queue handler:(nonnull void (^)(CLUpdate * _Nullable))handler { Stop(__func__); }
- (void)resume { Stop(__func__); }
- (void)pause { Stop(__func__); }
- (void)invalidate { Stop(__func__); }
@end

@implementation CLMonitor
+ (void)requestMonitorWithConfiguration:(nonnull CLMonitorConfiguration *)config completion:(nonnull void (^)(CLMonitor * _Nonnull))completionHandler { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSArray<NSString *> *)monitoredIdentifiers { Stop(__func__); }
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier assumedState:(CLMonitoringState)state { Stop(__func__); }
- (void)removeConditionFromMonitoringWithIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
- (nullable CLMonitoringRecord *)monitoringRecordForIdentifier:(nonnull NSString *)identifier { Stop(__func__); }
@end

@implementation CLMonitorConfiguration
- (NSString *)name { Stop(__func__); }
- (dispatch_queue_t)queue { Stop(__func__); }
- (void (^)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull))eventHandler { Stop(__func__); }
+ (nonnull CLMonitorConfiguration *)configWithMonitorName:(nonnull NSString *)name queue:(nonnull dispatch_queue_t)queue eventHandler:(nonnull void (^)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull))eventHandler { Stop(__func__); }
@end

@implementation CLMonitoringEvent
- (NSString *)identifier { Stop(__func__); }
- (__kindof CLCondition *)refinement { Stop(__func__); }
- (CLMonitoringState)state { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (BOOL)authorizationDenied { Stop(__func__); }
- (BOOL)authorizationDeniedGlobally { Stop(__func__); }
- (BOOL)authorizationRestricted { Stop(__func__); }
- (BOOL)insufficientlyInUse { Stop(__func__); }
- (BOOL)accuracyLimited { Stop(__func__); }
- (BOOL)conditionUnsupported { Stop(__func__); }
- (BOOL)conditionLimitExceeded { Stop(__func__); }
- (BOOL)persistenceUnavailable { Stop(__func__); }
- (BOOL)serviceSessionRequired { Stop(__func__); }
- (BOOL)authorizationRequestInProgress { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLMonitoringRecord
- (__kindof CLCondition *)condition { Stop(__func__); }
- (CLMonitoringEvent *)lastEvent { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLPlacemark
- (nonnull instancetype)initWithPlacemark:(nonnull CLPlacemark *)placemark { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (CLRegion *)region { Stop(__func__); }
- (NSTimeZone *)timeZone { Stop(__func__); }
- (NSDictionary *)addressDictionary { Stop(__func__); }
- (NSString *)name { Stop(__func__); }
- (NSString *)thoroughfare { Stop(__func__); }
- (NSString *)subThoroughfare { Stop(__func__); }
- (NSString *)locality { Stop(__func__); }
- (NSString *)subLocality { Stop(__func__); }
- (NSString *)administrativeArea { Stop(__func__); }
- (NSString *)subAdministrativeArea { Stop(__func__); }
- (NSString *)postalCode { Stop(__func__); }
- (NSString *)ISOcountryCode { Stop(__func__); }
- (NSString *)country { Stop(__func__); }
- (NSString *)inlandWater { Stop(__func__); }
- (NSString *)ocean { Stop(__func__); }
- (NSArray<NSString *> *)areasOfInterest { Stop(__func__); }
- (CNPostalAddress *)postalAddress { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLRegion
- (nonnull instancetype)initCircularRegionWithCenter:(CLLocationCoordinate2D)center radius:(CLLocationDistance)radius identifier:(nonnull NSString *)identifier { Stop(__func__); }
- (CLLocationCoordinate2D)center { Stop(__func__); }
- (CLLocationDistance)radius { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (BOOL)notifyOnEntry { Stop(__func__); }
- (void)setNotifyOnEntry:(BOOL)value { Stop(__func__); }
- (BOOL)notifyOnExit { Stop(__func__); }
- (void)setNotifyOnExit:(BOOL)value { Stop(__func__); }
- (BOOL)containsCoordinate:(CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLUpdate
- (BOOL)authorizationDenied { Stop(__func__); }
- (BOOL)authorizationDeniedGlobally { Stop(__func__); }
- (BOOL)authorizationRestricted { Stop(__func__); }
- (BOOL)isStationary { Stop(__func__); }
- (BOOL)stationary { Stop(__func__); }
- (BOOL)insufficientlyInUse { Stop(__func__); }
- (BOOL)locationUnavailable { Stop(__func__); }
- (BOOL)accuracyLimited { Stop(__func__); }
- (BOOL)serviceSessionRequired { Stop(__func__); }
- (BOOL)authorizationRequestInProgress { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
@end

@implementation CLVisit
- (NSDate *)arrivalDate { Stop(__func__); }
- (NSDate *)departureDate { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (CLLocationAccuracy)horizontalAccuracy { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
