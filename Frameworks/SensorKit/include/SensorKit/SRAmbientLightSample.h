#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRAmbientLightSensorPlacement : NSInteger;
typedef enum SRAmbientLightSensorPlacement SRAmbientLightSensorPlacement;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos) SRAmbientLightSensorPlacement : NSInteger {
    SRAmbientLightSensorPlacementUnknown,
    SRAmbientLightSensorPlacementFrontTop,
    SRAmbientLightSensorPlacementFrontBottom,
    SRAmbientLightSensorPlacementFrontRight,
    SRAmbientLightSensorPlacementFrontLeft,
    SRAmbientLightSensorPlacementFrontTopRight,
    SRAmbientLightSensorPlacementFrontTopLeft,
    SRAmbientLightSensorPlacementFrontBottomRight,
    SRAmbientLightSensorPlacementFrontBottomLeft
};

typedef struct {
    Float32 x;
    Float32 y;
} SRAmbientLightChromaticity API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, macos, visionos, tvos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRAmbientLightSample : NSObject
@property (readonly) SRAmbientLightSensorPlacement placement;
@property (readonly) SRAmbientLightChromaticity chromaticity;
@property (readonly, copy) NSMeasurement<NSUnitIlluminance *> * _Nonnull lux;
@end

#ifdef __cplusplus
}
#endif
