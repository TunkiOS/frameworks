#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How far the user walked during a time.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos)
@interface CMPedometerData : NSObject <NSSecureCoding, NSCopying>
/// When it began.
@property (readonly, nonatomic) NSDate * _Nonnull startDate;
/// When it ended.
@property (readonly, nonatomic) NSDate * _Nonnull endDate;
/// How many steps they took.
@property (readonly, nonatomic) NSNumber * _Nonnull numberOfSteps;
/// How many meters that was.
@property (readonly, nonatomic, nullable) NSNumber *distance;
/// How many floors they went up.
@property (readonly, nonatomic, nullable) NSNumber *floorsAscended;
/// How many floors they went down.
@property (readonly, nonatomic, nullable) NSNumber *floorsDescended;
/// Seconds for a meter, now.
@property (readonly, nonatomic, nullable) NSNumber *currentPace API_AVAILABLE(ios(9.0));
/// Steps in a second, now.
@property (readonly, nonatomic, nullable) NSNumber *currentCadence API_AVAILABLE(ios(9.0));
/// Seconds for a meter, while they were moving.
@property (readonly, nonatomic, nullable) NSNumber *averageActivePace API_AVAILABLE(ios(10.0));
@end

enum __attribute__((enum_extensibility(open))) CMPedometerEventType : NSInteger;
typedef enum CMPedometerEventType CMPedometerEventType;

/// What a walker did.
enum API_AVAILABLE(ios(10.0), watchos(3.0)) CMPedometerEventType : NSInteger {
    /// They stopped.
    CMPedometerEventTypePause,
    /// They went on.
    CMPedometerEventTypeResume
};

/// Something that a walker did.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0))
@interface CMPedometerEvent : NSObject <NSSecureCoding, NSCopying>
/// When it was.
@property (readonly, nonatomic) NSDate * _Nonnull date;
/// What it was.
@property (readonly, nonatomic) CMPedometerEventType type;
@end

/// Gets steps.
typedef void (^CMPedometerHandler)(CMPedometerData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(visionos);
/// Is told when the user stops or goes on.
typedef void (^CMPedometerEventHandler)(CMPedometerEvent * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(visionos);

/// Counts steps.
__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos)
@interface CMPedometer : NSObject
/// Whether steps can be counted.
+ (BOOL)isStepCountingAvailable;
/// Whether the distance can be measured.
+ (BOOL)isDistanceAvailable;
/// Whether floors can be counted.
+ (BOOL)isFloorCountingAvailable;
/// Whether the pace can be measured.
+ (BOOL)isPaceAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(9.0));
/// Whether the cadence can be measured.
+ (BOOL)isCadenceAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos);
/// Whether it can be told that the user stops or goes on.
+ (BOOL)isPedometerEventTrackingAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// Finds the steps between two dates.
- (void)queryPedometerDataFromDate:(nonnull NSDate *)start toDate:(nonnull NSDate *)end withHandler:(nonnull CMPedometerHandler)handler;
/// Starts to count steps since a date.
- (void)startPedometerUpdatesFromDate:(nonnull NSDate *)start withHandler:(nonnull CMPedometerHandler)handler;
/// Stops counting steps.
- (void)stopPedometerUpdates;
/// Starts to tell when the user stops or goes on.
- (void)startPedometerEventUpdatesWithHandler:(nonnull CMPedometerEventHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
/// Stops telling when the user stops or goes on.
- (void)stopPedometerEventUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
