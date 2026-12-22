#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKAudiogramSensitivityPointClampingRange;
@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKAudiogramConductionType : NSInteger;
typedef enum HKAudiogramConductionType HKAudiogramConductionType;

enum API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1)) HKAudiogramConductionType : NSInteger {
    HKAudiogramConductionTypeAir = 0
};
enum __attribute__((enum_extensibility(open))) HKAudiogramSensitivityTestSide : NSInteger;
typedef enum HKAudiogramSensitivityTestSide HKAudiogramSensitivityTestSide;

enum API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1)) HKAudiogramSensitivityTestSide : NSInteger {
    HKAudiogramSensitivityTestSideLeft = 0,
    HKAudiogramSensitivityTestSideRight = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.1), watchos(11.1), macCatalyst(18.1), macos(15.1), visionos(2.1))
@interface HKAudiogramSensitivityTest : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull sensitivity;
@property (readonly, assign, nonatomic) HKAudiogramConductionType type;
@property (readonly, assign, nonatomic) BOOL masked;
@property (readonly, assign, nonatomic) HKAudiogramSensitivityTestSide side;
@property (readonly, copy, nonatomic, nullable) HKAudiogramSensitivityPointClampingRange *clampingRange;
- (nullable instancetype)initWithSensitivity:(nonnull HKQuantity *)sensitivity type:(HKAudiogramConductionType)type masked:(BOOL)masked side:(HKAudiogramSensitivityTestSide)side clampingRange:(nullable HKAudiogramSensitivityPointClampingRange *)clampingRange error:(NSError * _Nullable * _Nullable)errorOut;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
