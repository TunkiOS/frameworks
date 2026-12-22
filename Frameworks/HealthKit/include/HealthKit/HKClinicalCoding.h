#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKClinicalCoding : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSString * _Nonnull system;
@property (readonly, copy, nonatomic, nullable) NSString *version;
@property (readonly, copy, nonatomic) NSString * _Nonnull code;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithSystem:(nonnull NSString *)system version:(nullable NSString *)version code:(nonnull NSString *)code;
@end

#ifdef __cplusplus
}
#endif
