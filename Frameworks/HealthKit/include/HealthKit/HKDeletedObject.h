#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKDeletedObject : NSObject <NSSecureCoding>
@property (readonly, strong) NSUUID * _Nonnull UUID;
@property (readonly, copy, nullable) NSDictionary<NSString *,id> *metadata API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(13.0), watchos(4.0));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
