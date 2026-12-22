#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKPrismBase : NSInteger;
typedef enum HKPrismBase HKPrismBase;

enum API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) HKPrismBase : NSInteger {
    HKPrismBaseNone = 0,
    HKPrismBaseUp,
    HKPrismBaseDown,
    HKPrismBaseIn,
    HKPrismBaseOut
};
enum __attribute__((enum_extensibility(open))) HKVisionEye : NSInteger;
typedef enum HKVisionEye HKVisionEye;

enum API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0)) HKVisionEye : NSInteger {
    HKVisionEyeLeft = 1,
    HKVisionEyeRight
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), watchos(9.0), macCatalyst(16.0), macos(13.0))
@interface HKVisionPrism : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull amount;
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull angle;
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull verticalAmount;
@property (readonly, copy, nonatomic) HKQuantity * _Nonnull horizontalAmount;
@property (readonly, nonatomic) HKPrismBase verticalBase;
@property (readonly, nonatomic) HKPrismBase horizontalBase;
@property (readonly, assign, nonatomic) HKVisionEye eye;
- (nonnull instancetype)initWithAmount:(nonnull HKQuantity *)amount angle:(nonnull HKQuantity *)angle eye:(HKVisionEye)eye;
- (nonnull instancetype)initWithVerticalAmount:(nonnull HKQuantity *)verticalAmount verticalBase:(HKPrismBase)verticalBase horizontalAmount:(nonnull HKQuantity *)horizontalAmount horizontalBase:(HKPrismBase)horizontalBase eye:(HKVisionEye)eye;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
