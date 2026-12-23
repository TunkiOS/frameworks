#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMWaterSubmersionState : NSInteger;
typedef enum CMWaterSubmersionState CMWaterSubmersionState;

/// Whether the device is in water.
enum __attribute__((swift_name("CMWaterSubmersionEvent.State"))) CMWaterSubmersionState : NSInteger {
    /// It isn't known.
    CMWaterSubmersionStateUnknown = 0,
    /// It isn't.
    CMWaterSubmersionStateNotSubmerged,
    /// It is.
    CMWaterSubmersionStateSubmerged
};
enum __attribute__((enum_extensibility(open))) CMWaterSubmersionDepthState : NSInteger;
typedef enum CMWaterSubmersionDepthState CMWaterSubmersionDepthState;

/// How deep the device is in water.
enum __attribute__((swift_name("CMWaterSubmersionMeasurement.DepthState"))) CMWaterSubmersionDepthState : NSInteger {
    /// It isn't known.
    CMWaterSubmersionDepthStateUnknown = 0,
    /// It isn't in water.
    CMWaterSubmersionDepthStateNotSubmerged = 100,
    /// Less than a meter.
    CMWaterSubmersionDepthStateSubmergedShallow = 200,
    /// More than a meter.
    CMWaterSubmersionDepthStateSubmergedDeep = 300,
    /// Nearly as deep as it can be measured.
    CMWaterSubmersionDepthStateApproachingMaxDepth = 400,
    /// Deeper than it should be measured.
    CMWaterSubmersionDepthStatePastMaxDepth = 500,
    /// So deep that it can't be measured.
    CMWaterSubmersionDepthStateSensorDepthError = 600
};

/// The device went into water or came out.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionEvent : NSObject <NSSecureCoding, NSCopying>
/// When it was.
@property (readonly, nonatomic) NSDate * _Nonnull date;
/// Whether it is in water now.
@property (readonly, nonatomic) CMWaterSubmersionState state;
@end

/// How deep the device is.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterSubmersionMeasurement : NSObject <NSSecureCoding, NSCopying>
/// When it was measured.
@property (readonly, nonatomic) NSDate * _Nonnull date;
/// How far below the surface it is, or nil if it isn't in water.
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitLength *> *depth;
/// The pressure around it, or nil.
@property (readonly, nonatomic, nullable) NSMeasurement<NSUnitPressure *> *pressure;
/// The pressure of the air at the surface.
@property (readonly, nonatomic) NSMeasurement<NSUnitPressure *> * _Nonnull surfacePressure;
/// How deep it is, in steps.
@property (readonly, nonatomic) CMWaterSubmersionDepthState submersionState;
@end

/// How warm the water is.
__attribute__((visibility("default"))) API_AVAILABLE(watchos(9.0), ios(16.0)) API_UNAVAILABLE(macos, tvos, macCatalyst)
@interface CMWaterTemperature : NSObject <NSSecureCoding, NSCopying>
/// When it was measured.
@property (readonly, nonatomic) NSDate * _Nonnull date;
/// The temperature.
@property (readonly, nonatomic) NSMeasurement<NSUnitTemperature *> * _Nonnull temperature;
/// How far that may be off.
@property (readonly, nonatomic) NSMeasurement<NSUnitTemperature *> * _Nonnull temperatureUncertainty;
@end

#ifdef __cplusplus
}
#endif
