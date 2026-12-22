#pragma once
#include <os/availability.h>
#import <SensorKit/SRAbsoluteTime.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SRDeletionReason : NSInteger;
typedef enum SRDeletionReason SRDeletionReason;

enum API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos) SRDeletionReason : NSInteger {
    SRDeletionReasonUserInitiated,
    SRDeletionReasonLowDiskSpace,
    SRDeletionReasonAgeLimit,
    SRDeletionReasonNoInterestedClients,
    SRDeletionReasonSystemInitiated
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(watchos, visionos, tvos, macos)
@interface SRDeletionRecord : NSObject <NSSecureCoding>
@property (readonly) SRAbsoluteTime startTime;
@property (readonly) SRAbsoluteTime endTime;
@property (readonly) SRDeletionReason reason;
@end

#ifdef __cplusplus
}
#endif
