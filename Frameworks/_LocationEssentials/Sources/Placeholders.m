// Placeholder bodies for what _LocationEssentials declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <_LocationEssentials/CLEssentialsAvailability.h>
#import <_LocationEssentials/CLLocationEssentials.h>
#import <_LocationEssentials/LocationEssentials.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "_LocationEssentials: %s is not implemented\n", name);
    abort();
}

BOOL CLLocationCoordinate2DIsValid(CLLocationCoordinate2D coord) { Stop(__func__); }
CLLocationCoordinate2D CLLocationCoordinate2DMake(CLLocationDegrees latitude, CLLocationDegrees longitude) { Stop(__func__); }

@implementation CLFloor
- (NSInteger)level { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLLocation
- (nonnull instancetype)initWithLatitude:(CLLocationDegrees)latitude longitude:(CLLocationDegrees)longitude { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy timestamp:(nonnull NSDate *)timestamp { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course speed:(CLLocationSpeed)speed timestamp:(nonnull NSDate *)timestamp { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp { Stop(__func__); }
- (nonnull instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate altitude:(CLLocationDistance)altitude horizontalAccuracy:(CLLocationAccuracy)hAccuracy verticalAccuracy:(CLLocationAccuracy)vAccuracy course:(CLLocationDirection)course courseAccuracy:(CLLocationDirectionAccuracy)courseAccuracy speed:(CLLocationSpeed)speed speedAccuracy:(CLLocationSpeedAccuracy)speedAccuracy timestamp:(nonnull NSDate *)timestamp sourceInfo:(nonnull CLLocationSourceInformation *)sourceInfo { Stop(__func__); }
- (CLLocationCoordinate2D)coordinate { Stop(__func__); }
- (CLLocationDistance)altitude { Stop(__func__); }
- (CLLocationDistance)ellipsoidalAltitude { Stop(__func__); }
- (CLLocationAccuracy)horizontalAccuracy { Stop(__func__); }
- (CLLocationAccuracy)verticalAccuracy { Stop(__func__); }
- (CLLocationDirection)course { Stop(__func__); }
- (CLLocationDirectionAccuracy)courseAccuracy { Stop(__func__); }
- (CLLocationSpeed)speed { Stop(__func__); }
- (CLLocationSpeedAccuracy)speedAccuracy { Stop(__func__); }
- (NSDate *)timestamp { Stop(__func__); }
- (CLFloor *)floor { Stop(__func__); }
- (CLLocationSourceInformation *)sourceInformation { Stop(__func__); }
- (CLLocationDistance)getDistanceFrom:(nonnull const CLLocation *)location { Stop(__func__); }
- (CLLocationDistance)distanceFromLocation:(nonnull const CLLocation *)location { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLLocationSourceInformation
- (nonnull instancetype)initWithSoftwareSimulationState:(BOOL)isSoftware andExternalAccessoryState:(BOOL)isAccessory { Stop(__func__); }
- (BOOL)isSimulatedBySoftware { Stop(__func__); }
- (BOOL)isProducedByAccessory { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
