#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>
#import <Intents/INCarChargingConnectorType.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INGetCarPowerLevelStatusIntentResponseCode : NSInteger;
typedef enum INGetCarPowerLevelStatusIntentResponseCode INGetCarPowerLevelStatusIntentResponseCode;

/// What can become of a request to get car power level status.
enum API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos) INGetCarPowerLevelStatusIntentResponseCode : NSInteger {
    /// Nothing was said.
    INGetCarPowerLevelStatusIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INGetCarPowerLevelStatusIntentResponseCodeReady,
    /// It is being done.
    INGetCarPowerLevelStatusIntentResponseCodeInProgress,
    /// It was done.
    INGetCarPowerLevelStatusIntentResponseCodeSuccess,
    /// It failed.
    INGetCarPowerLevelStatusIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INGetCarPowerLevelStatusIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to get car power level status.
API_AVAILABLE(ios(10.3), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INGetCarPowerLevelStatusIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INGetCarPowerLevelStatusIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INGetCarPowerLevelStatusIntentResponseCode code;
/// The car identifier.
@property (readwrite, copy, atomic, nullable) NSString *carIdentifier API_AVAILABLE(ios(14.0), watchos(7.0));
/// The fuel percent remaining.
@property (readwrite, copy, atomic, nullable) NSNumber *fuelPercentRemaining __attribute__((swift_private));
/// The charge percent remaining.
@property (readwrite, copy, atomic, nullable) NSNumber *chargePercentRemaining __attribute__((swift_private));
/// The distance remaining.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemaining;
/// Whether it is charging.
@property (readwrite, copy, atomic, nullable) NSNumber *charging __attribute__((swift_private)) API_AVAILABLE(ios(12.0), watchos(5.0));
/// How many minutes it takes until it is charged.
@property (readwrite, copy, atomic, nullable) NSNumber *minutesToFull __attribute__((swift_private)) API_AVAILABLE(ios(12.0), watchos(5.0));
/// The maximum distance.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistance API_AVAILABLE(ios(14.0), watchos(7.0));
/// The distance remaining electric.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemainingElectric API_AVAILABLE(ios(14.0), watchos(7.0));
/// The maximum distance electric.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistanceElectric API_AVAILABLE(ios(14.0), watchos(7.0));
/// The distance remaining fuel.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *distanceRemainingFuel API_AVAILABLE(ios(14.0), watchos(7.0));
/// The maximum distance fuel.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitLength *> *maximumDistanceFuel API_AVAILABLE(ios(14.0), watchos(7.0));
/// The consumption formula arguments.
@property (readwrite, copy, atomic, nullable) NSDictionary<NSString *,id> *consumptionFormulaArguments API_AVAILABLE(ios(14.0), watchos(7.0));
/// The charging formula arguments.
@property (readwrite, copy, atomic, nullable) NSDictionary<NSString *,id> *chargingFormulaArguments API_AVAILABLE(ios(14.0), watchos(7.0));
/// The date of last state update.
@property (readwrite, copy, atomic, nullable) NSDateComponents *dateOfLastStateUpdate API_AVAILABLE(ios(14.0), watchos(7.0));
/// The active connector.
@property (readwrite, copy, atomic, nullable) INCarChargingConnectorType activeConnector API_AVAILABLE(ios(14.0), watchos(7.0));
/// The maximum battery capacity.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *maximumBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
/// The current battery capacity.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *currentBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
/// The minimum battery capacity.
@property (readwrite, copy, atomic, nullable) NSMeasurement<NSUnitEnergy *> *minimumBatteryCapacity API_AVAILABLE(ios(14.0), watchos(7.0));
@end

#ifdef __cplusplus
}
#endif
