#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSObject.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLSProgressReportingCapabilityKind : NSInteger;
typedef enum CLSProgressReportingCapabilityKind CLSProgressReportingCapabilityKind;

enum __attribute__((swift_name("CLSProgressReportingCapability.Kind"))) API_AVAILABLE(ios(14), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos) CLSProgressReportingCapabilityKind : NSInteger {
    CLSProgressReportingCapabilityKindDuration = 0,
    CLSProgressReportingCapabilityKindPercent,
    CLSProgressReportingCapabilityKindBinary,
    CLSProgressReportingCapabilityKindQuantity,
    CLSProgressReportingCapabilityKindScore
};

API_AVAILABLE(ios(14), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSProgressReportingCapability : CLSObject
@property (readonly, assign, nonatomic) CLSProgressReportingCapabilityKind kind;
@property (readonly, copy, nonatomic, nullable) NSString *details;
- (nonnull instancetype)initWithKind:(CLSProgressReportingCapabilityKind)kind details:(nullable NSString *)details;
@end

#ifdef __cplusplus
}
#endif
