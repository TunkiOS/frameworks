#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKElectrocardiogram.h>
#import <HealthKit/HKQuery.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) __attribute__((swift_name("HKElectrocardiogram.VoltageMeasurement")))
@interface HKElectrocardiogramVoltageMeasurement : NSObject <NSCopying>
@property (readonly, assign, nonatomic) NSTimeInterval timeSinceSampleStart;
- (nullable HKQuantity *)quantityForLead:(HKElectrocardiogramLead)lead;
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0))
@interface HKElectrocardiogramQuery : HKQuery
- (nonnull instancetype)initWithElectrocardiogram:(nonnull HKElectrocardiogram *)electrocardiogram dataHandler:(nonnull void (^)(HKElectrocardiogramQuery * _Nonnull __strong, HKElectrocardiogramVoltageMeasurement * _Nullable __strong, BOOL, NSError * _Nullable))dataHandler __attribute__((swift_name("init(electrocardiogram:dataHandler:)"))) __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
