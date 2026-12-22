#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCarChargingConnectorType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetCarPowerLevelStatusIntentResponseCode : NSInteger;
typedef enum INGetCarPowerLevelStatusIntentResponseCode INGetCarPowerLevelStatusIntentResponseCode;

enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INGetCarPowerLevelStatusIntentResponseCode : NSInteger {
    INGetCarPowerLevelStatusIntentResponseCodeUnspecified = 0,
    INGetCarPowerLevelStatusIntentResponseCodeReady,
    INGetCarPowerLevelStatusIntentResponseCodeInProgress,
    INGetCarPowerLevelStatusIntentResponseCodeSuccess,
    INGetCarPowerLevelStatusIntentResponseCodeFailure,
    INGetCarPowerLevelStatusIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarPowerLevelStatusIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INGetCarPowerLevelStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INGetCarPowerLevelStatusIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSString *carIdentifier API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSNumber *fuelPercentRemaining __attribute__((swift_private));
@property (readwrite, copy, atomic, nullable) NSNumber *chargePercentRemaining __attribute__((swift_private));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemaining;
@property (readwrite, copy, atomic, nullable) NSNumber *charging __attribute__((swift_private)) API_AVAILABLE(ios(12.0), watchos(5.0));
@property (readwrite, copy, atomic, nullable) NSNumber *minutesToFull __attribute__((swift_private)) API_AVAILABLE(ios(12.0), watchos(5.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistance API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemainingElectric API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistanceElectric API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemainingFuel API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistanceFuel API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSDictionary<NSString *,id> *consumptionFormulaArguments API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSDictionary<NSString *,id> *chargingFormulaArguments API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSDateComponents *dateOfLastStateUpdate API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) INCarChargingConnectorType activeConnector API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *maximumBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *currentBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *minimumBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
