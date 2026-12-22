#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SRWristTemperatureCondition : NSUInteger;
typedef enum SRWristTemperatureCondition SRWristTemperatureCondition;

enum API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRWristTemperatureCondition : NSUInteger {
    SRWristTemperatureConditionNone = 0,
    SRWristTemperatureConditionOffWrist = 1 << 0,
    SRWristTemperatureConditionOnCharger = 1 << 1,
    SRWristTemperatureConditionInMotion = 1 << 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRWristTemperature : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSDate * _Nonnull timestamp;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitTemperature *> * _Nonnull value;
@property (readonly, nonatomic) SRWristTemperatureCondition condition;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitTemperature *> * _Nonnull errorEstimate;
@end

#ifdef __cplusplus
}
#endif
