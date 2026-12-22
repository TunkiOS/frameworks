#pragma once
#include <os/availability.h>
#import <SensorKit/SRDefines.h>
#import <SensorKit/SRElectrocardiogramSession.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SRElectrocardiogramDataFlags : NSUInteger;
typedef enum SRElectrocardiogramDataFlags SRElectrocardiogramDataFlags;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRElectrocardiogramDataFlags : NSUInteger {
    SRElectrocardiogramDataFlagsNone = 0,
    SRElectrocardiogramDataFlagsSignalInvalid = 1 << 0,
    SRElectrocardiogramDataFlagsCrownTouched = 1 << 1
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRElectrocardiogramData : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, assign, nonatomic) SRElectrocardiogramDataFlags flags;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitElectricPotentialDifference *> * _Nonnull value;
@end

enum __attribute__((enum_extensibility(open))) SRElectrocardiogramLead : NSInteger;
typedef enum SRElectrocardiogramLead SRElectrocardiogramLead;

enum API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRElectrocardiogramLead : NSInteger {
    SRElectrocardiogramLeadRightArmMinusLeftArm = 1,
    SRElectrocardiogramLeadLeftArmMinusRightArm
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRElectrocardiogramSample : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, strong) NSDate * _Nonnull date;
@property (readonly, nonatomic, strong) NSMeasurement<NSUnitFrequency *> * _Nonnull frequency;
@property (readonly, nonatomic, strong) SRElectrocardiogramSession * _Nonnull session;
@property (readonly, assign, nonatomic) SRElectrocardiogramLead lead;
@property (readonly, copy, nonatomic) NSArray<SRElectrocardiogramData *> * _Nonnull data;
@end

#ifdef __cplusplus
}
#endif
