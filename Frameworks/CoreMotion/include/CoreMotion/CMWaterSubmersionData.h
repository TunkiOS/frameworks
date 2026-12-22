#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMWaterSubmersionState : NSInteger;
typedef enum CMWaterSubmersionState CMWaterSubmersionState;

enum __attribute__((swift_name("CMWaterSubmersionEvent.State"))) CMWaterSubmersionState : NSInteger {
    CMWaterSubmersionStateUnknown = 0,
    CMWaterSubmersionStateNotSubmerged,
    CMWaterSubmersionStateSubmerged
};
enum __attribute__((enum_extensibility(open))) CMWaterSubmersionDepthState : NSInteger;
typedef enum CMWaterSubmersionDepthState CMWaterSubmersionDepthState;

enum __attribute__((swift_name("CMWaterSubmersionMeasurement.DepthState"))) CMWaterSubmersionDepthState : NSInteger {
    CMWaterSubmersionDepthStateUnknown = 0,
    CMWaterSubmersionDepthStateNotSubmerged = 100,
    CMWaterSubmersionDepthStateSubmergedShallow = 200,
    CMWaterSubmersionDepthStateSubmergedDeep = 300,
    CMWaterSubmersionDepthStateApproachingMaxDepth = 400,
    CMWaterSubmersionDepthStatePastMaxDepth = 500,
    CMWaterSubmersionDepthStateSensorDepthError = 600
};

__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionEvent : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic) CMWaterSubmersionState state;
@end

__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionMeasurement : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitLength *> *depth;
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitPressure *> *pressure;
@property (readonly, nonatomic) NSMeasurement<NSUnitPressure *> * _Nonnull surfacePressure;
@property (readonly, nonatomic) CMWaterSubmersionDepthState submersionState;
@end

__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterTemperature : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic) NSMeasurement<NSUnitTemperature *> * _Nonnull temperature;
@property (readonly, nonatomic) NSMeasurement<NSUnitTemperature *> * _Nonnull temperatureUncertainty;
@end

#ifdef __cplusplus
}
#endif
