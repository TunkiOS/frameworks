#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

typedef NSString *HKHealthConceptDomain __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKHealthConceptDomain _Nonnull HKHealthConceptDomainMedication API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.0), watchos(26.0), macCatalyst(26.0), macos(26.0), visionos(26.0))
@interface HKHealthConceptIdentifier : NSObject <NSSecureCoding, NSCopying>
@property (readonly, copy, nonatomic) HKHealthConceptDomain _Nonnull domain;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
