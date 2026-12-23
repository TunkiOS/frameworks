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

/// How sure it is what the user does.
enum CMMotionActivityConfidence : NSInteger {
    /// Not very.
    CMMotionActivityConfidenceLow = 0,
    /// Rather sure.
    CMMotionActivityConfidenceMedium,
    /// Sure.
    CMMotionActivityConfidenceHigh
};

/// What the user does. Several can be true at once, or none.
__attribute__((visibility("default"))) API_AVAILABLE(ios(7.0), macos(15.0)) API_UNAVAILABLE(visionos)
@interface CMMotionActivity : CMLogItem
/// How sure it is.
@property (readonly, nonatomic) CMMotionActivityConfidence confidence;
/// When it began.
@property (readonly, nonatomic) NSDate * _Nonnull startDate;
/// Something that can't be told.
@property (readonly, nonatomic) BOOL unknown;
/// The device doesn't move.
@property (readonly, nonatomic) BOOL stationary;
/// Walking.
@property (readonly, nonatomic) BOOL walking;
/// Running.
@property (readonly, nonatomic) BOOL running;
/// In a car or train.
@property (readonly, nonatomic) BOOL automotive;
/// On a bicycle.
@property (readonly, nonatomic) BOOL cycling API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
