#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos)
@interface CMPedometerData : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSDate * _Nonnull startDate;
@property (readonly, nonatomic) NSDate * _Nonnull endDate;
@property (readonly, nonatomic) NSNumber * _Nonnull numberOfSteps;
@property (readonly, nonatomic, nullable) NSNumber *distance;
@property (readonly, nonatomic, nullable) NSNumber *floorsAscended;
@property (readonly, nonatomic, nullable) NSNumber *floorsDescended;
@property (readonly, nonatomic, nullable) NSNumber *currentPace API_AVAILABLE(ios(9.0));
@property (readonly, nonatomic, nullable) NSNumber *currentCadence API_AVAILABLE(ios(9.0));
@property (readonly, nonatomic, nullable) NSNumber *averageActivePace API_AVAILABLE(ios(10.0));
@end

enum __attribute__((enum_extensibility(open))) CMPedometerEventType : NSInteger;
typedef enum CMPedometerEventType CMPedometerEventType;

enum API_AVAILABLE(ios(10.0), watchos(3.0)) CMPedometerEventType : NSInteger {
    CMPedometerEventTypePause,
    CMPedometerEventTypeResume
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0))
@interface CMPedometerEvent : NSObject <NSSecureCoding, NSCopying>
@property (readonly, nonatomic) NSDate * _Nonnull date;
@property (readonly, nonatomic) CMPedometerEventType type;
@end

typedef void (^CMPedometerHandler)(CMPedometerData * _Nullable __strong, NSError * _Nullable) API_UNAVAILABLE(visionos);
typedef void (^CMPedometerEventHandler)(CMPedometerEvent * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(visionos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0)) API_UNAVAILABLE(visionos)
@interface CMPedometer : NSObject
+ (BOOL)isStepCountingAvailable;
+ (BOOL)isDistanceAvailable;
+ (BOOL)isFloorCountingAvailable;
+ (BOOL)isPaceAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(9.0));
+ (BOOL)isCadenceAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(9.0)) API_UNAVAILABLE(macos);
+ (BOOL)isPedometerEventTrackingAvailable __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
+ (CMAuthorizationStatus)authorizationStatus __attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
- (void)queryPedometerDataFromDate:(nonnull NSDate *)start toDate:(nonnull NSDate *)end withHandler:(nonnull CMPedometerHandler)handler;
- (void)startPedometerUpdatesFromDate:(nonnull NSDate *)start withHandler:(nonnull CMPedometerHandler)handler;
- (void)stopPedometerUpdates;
- (void)startPedometerEventUpdatesWithHandler:(nonnull CMPedometerEventHandler)handler __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
- (void)stopPedometerEventUpdates __attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), watchos(3.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
