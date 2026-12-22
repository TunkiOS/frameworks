#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKLiveWorkoutBuilder.h>
#import <HealthKit/HKMetadata.h>
#import <HealthKit/HKWorkout.h>
#import <HealthKit/HKWorkoutActivity.h>
#import <HealthKit/HKWorkoutBuilder.h>
#import <HealthKit/HKWorkoutConfiguration.h>

@class HKHealthStore;
@class HKLiveWorkoutBuilder;
@class HKQuantityType;
@protocol HKWorkoutSessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKWorkoutSessionState : NSInteger;
typedef enum HKWorkoutSessionState HKWorkoutSessionState;

enum API_AVAILABLE(ios(17.0), watchos(2.0)) HKWorkoutSessionState : NSInteger {
    HKWorkoutSessionStateNotStarted = 1,
    HKWorkoutSessionStateRunning,
    HKWorkoutSessionStateEnded,
    HKWorkoutSessionStatePaused API_AVAILABLE(watchos(3.0)),
    HKWorkoutSessionStatePrepared API_AVAILABLE(watchos(5.0)),
    HKWorkoutSessionStateStopped API_AVAILABLE(watchos(5.0))
};
enum __attribute__((enum_extensibility(open))) HKWorkoutSessionType : NSInteger;
typedef enum HKWorkoutSessionType HKWorkoutSessionType;

enum API_AVAILABLE(ios(17.0), watchos(10.0)) HKWorkoutSessionType : NSInteger {
    HKWorkoutSessionTypePrimary = 0,
    HKWorkoutSessionTypeMirrored
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), watchos(2.0))
@interface HKWorkoutSession : NSObject <NSSecureCoding>
@property (readonly) HKWorkoutActivityType activityType API_DEPRECATED("No longer supported.", watchos(2.0, 3.0));
@property (readonly) HKWorkoutSessionLocationType locationType API_DEPRECATED("No longer supported.", watchos(2.0, 3.0));
@property (readonly, copy) HKWorkoutConfiguration * _Nonnull workoutConfiguration API_AVAILABLE(ios(17.0), watchos(3.0));
@property (weak, nullable) id<HKWorkoutSessionDelegate> delegate;
@property (readonly) HKWorkoutSessionState state;
@property (readonly) HKWorkoutSessionType type API_AVAILABLE(ios(17.0), watchos(10.0));
@property (readonly, nullable) NSDate *startDate;
@property (readonly, nullable) NSDate *endDate;
@property (readonly, copy) HKWorkoutActivity * _Nonnull currentActivity API_AVAILABLE(ios(17.0), watchos(9.0));
- (nonnull instancetype)initWithActivityType:(HKWorkoutActivityType)activityType locationType:(HKWorkoutSessionLocationType)locationType API_DEPRECATED("No longer supported.", watchos(2.0, 3.0)) API_UNAVAILABLE(ios, visionos, macos, macCatalyst, tvos);
- (nullable instancetype)initWithConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration error:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", watchos(3.0, 5.0)) API_UNAVAILABLE(ios, visionos, macos, macCatalyst, tvos);
- (nullable instancetype)initWithHealthStore:(nonnull HKHealthStore *)healthStore configuration:(nonnull HKWorkoutConfiguration *)workoutConfiguration error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(tvos, visionos, macos, macCatalyst);
- (nonnull instancetype)init __attribute__((unavailable));
- (void)prepare API_AVAILABLE(ios(17.0), watchos(5.0));
- (void)startActivityWithDate:(nullable NSDate *)date API_AVAILABLE(ios(17.0), watchos(5.0));
- (void)stopActivityWithDate:(nullable NSDate *)date API_AVAILABLE(ios(17.0), watchos(5.0));
- (void)end API_AVAILABLE(ios(17.0), watchos(5.0));
- (void)pause API_AVAILABLE(ios(17.0), watchos(5.0));
- (void)resume API_AVAILABLE(ios(17.0), watchos(5.0));
- (nonnull HKLiveWorkoutBuilder *)associatedWorkoutBuilder API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(tvos, visionos, macos, macCatalyst);
- (void)beginNewActivityWithConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration date:(nonnull NSDate *)date metadata:(nullable NSDictionary<NSString *,id> *)metadata API_AVAILABLE(ios(17.0), watchos(9.0)) __attribute__((swift_name("beginNewActivity(configuration:date:metadata:)")));
- (void)endCurrentActivityOnDate:(nonnull NSDate *)date API_AVAILABLE(ios(17.0), watchos(9.0));
- (void)startMirroringToCompanionDeviceWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(watchos(10.0)) API_UNAVAILABLE(ios, macos, macCatalyst, tvos) __attribute__((swift_async_error(zero_argument, 1)));
- (void)stopMirroringToCompanionDeviceWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(watchos(10.0)) API_UNAVAILABLE(ios, macos, macCatalyst, tvos) __attribute__((swift_async_error(zero_argument, 1)));
- (void)sendDataToRemoteWorkoutSession:(nonnull NSData *)data completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(17.0), watchos(10.0)) API_UNAVAILABLE(macos, macCatalyst, tvos) __attribute__((swift_name("sendToRemoteWorkoutSession(data:completion:)"))) __attribute__((swift_async_error(zero_argument, 1)));
@end

API_AVAILABLE(ios(17.0), watchos(2.0))
@protocol HKWorkoutSessionDelegate <NSObject>
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didChangeToState:(HKWorkoutSessionState)toState fromState:(HKWorkoutSessionState)fromState date:(nonnull NSDate *)date;
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didFailWithError:(nonnull NSError *)error;
@optional
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didGenerateEvent:(nonnull HKWorkoutEvent *)event API_AVAILABLE(ios(10.0), watchos(3.0));
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didBeginActivityWithConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration date:(nonnull NSDate *)date API_AVAILABLE(ios(17.0), watchos(9.0));
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didEndActivityWithConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration date:(nonnull NSDate *)date API_AVAILABLE(ios(17.0), watchos(9.0));
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didReceiveDataFromRemoteWorkoutSession:(nonnull NSArray<NSData *> *)data API_AVAILABLE(ios(17.0), watchos(10.0));
- (void)workoutSession:(nonnull HKWorkoutSession *)workoutSession didDisconnectFromRemoteDeviceWithError:(nullable NSError *)error API_AVAILABLE(ios(17.0), watchos(10.0));
@end

#ifdef __cplusplus
}
#endif
