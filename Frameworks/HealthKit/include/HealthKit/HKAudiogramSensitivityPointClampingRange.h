#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1))
@interface HKAudiogramSensitivityPointClampingRange : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic, nullable) HKQuantity *lowerBound;
@property (readonly, copy, nonatomic, nullable) HKQuantity *upperBound;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nullable instancetype)clampingRangeWithLowerBound:(nullable NSNumber *)lowerBound upperBound:(nullable NSNumber *)upperBound error:(NSError * _Nullable * _Nullable)errorOut;
@end

#ifdef __cplusplus
}
#endif
