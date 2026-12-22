#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <SensorKit/SRDefines.h>

typedef NSString *SRPhotoplethysmogramOpticalSampleCondition __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const SRPhotoplethysmogramOpticalSampleCondition SRPhotoplethysmogramOpticalSampleConditionSignalSaturation API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRPhotoplethysmogramOpticalSampleCondition SRPhotoplethysmogramOpticalSampleConditionUnreliableNoise API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRPhotoplethysmogramOpticalSample : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic) NSInteger emitter;
@property (readonly, nonatomic, strong) NSIndexSet * _Nonnull activePhotodiodeIndexes;
@property (readonly, assign, nonatomic) NSInteger signalIdentifier;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitLength *> * _Nonnull nominalWavelength;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitLength *> * _Nonnull effectiveWavelength;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitFrequency *> * _Nonnull samplingFrequency;
@property (readonly, assign, nonatomic) int64_t nanosecondsSinceStart;
@property (readonly, nonatomic, strong, nullable) NSNumber *normalizedReflectance __attribute__((swift_private));
@property (readonly, nonatomic, strong, nullable) NSNumber *whiteNoise __attribute__((swift_private));
@property (readonly, nonatomic, strong, nullable) NSNumber *pinkNoise __attribute__((swift_private));
@property (readonly, nonatomic, strong, nullable) NSNumber *backgroundNoise __attribute__((swift_private));
@property (readonly, nonatomic, strong, nullable) NSNumber *backgroundNoiseOffset __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<SRPhotoplethysmogramOpticalSampleCondition> * _Nonnull conditions;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRPhotoplethysmogramAccelerometerSample : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic) int64_t nanosecondsSinceStart;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitFrequency *> * _Nonnull samplingFrequency;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitAcceleration *> * _Nonnull x;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitAcceleration *> * _Nonnull y;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitAcceleration *> * _Nonnull z;
@end

typedef NSString *SRPhotoplethysmogramSampleUsage __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRPhotoplethysmogramSampleUsage SRPhotoplethysmogramSampleUsageForegroundHeartRate API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRPhotoplethysmogramSampleUsage SRPhotoplethysmogramSampleUsageDeepBreathing API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRPhotoplethysmogramSampleUsage SRPhotoplethysmogramSampleUsageForegroundBloodOxygen API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);
__attribute__((visibility("default"))) extern const SRPhotoplethysmogramSampleUsage SRPhotoplethysmogramSampleUsageBackgroundSystem API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRPhotoplethysmogramSample : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSDate * _Nonnull startDate;
@property (readonly, assign, nonatomic) int64_t nanosecondsSinceStart;
@property (readonly, copy, nonatomic) NSArray<SRPhotoplethysmogramSampleUsage> * _Nonnull usage;
@property (readonly, copy, nonatomic) NSArray<SRPhotoplethysmogramOpticalSample *> * _Nonnull opticalSamples;
@property (readonly, copy, nonatomic) NSArray<SRPhotoplethysmogramAccelerometerSample *> * _Nonnull accelerometerSamples;
@property (readonly, nonatomic, strong, nullable) NSMeasurement<NSUnitTemperature *> *temperature;
@end

#ifdef __cplusplus
}
#endif
