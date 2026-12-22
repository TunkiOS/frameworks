#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMLogItem.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CMMotionActivityConfidence : NSInteger;
typedef enum CMMotionActivityConfidence CMMotionActivityConfidence;

enum CMMotionActivityConfidence : NSInteger {
    CMMotionActivityConfidenceLow = 0,
    CMMotionActivityConfidenceMedium,
    CMMotionActivityConfidenceHigh
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(15.0)) API_UNAVAILABLE(visionos)
@interface CMMotionActivity : CMLogItem
@property (readonly, nonatomic) CMMotionActivityConfidence confidence;
@property (readonly, nonatomic) NSDate * _Nonnull startDate;
@property (readonly, nonatomic) BOOL unknown;
@property (readonly, nonatomic) BOOL stationary;
@property (readonly, nonatomic) BOOL walking;
@property (readonly, nonatomic) BOOL running;
@property (readonly, nonatomic) BOOL automotive;
@property (readonly, nonatomic) BOOL cycling API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
