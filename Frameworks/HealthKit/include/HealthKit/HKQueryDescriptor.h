#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKObjectType.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0))
@interface HKQueryDescriptor : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) HKSampleType * _Nonnull sampleType;
@property (readonly, copy, nonatomic, nullable) NSPredicate *predicate;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithSampleType:(nonnull HKSampleType *)sampleType predicate:(nullable NSPredicate *)predicate __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
