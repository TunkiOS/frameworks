#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKCharacteristicObjects.h>
#import <HealthKit/HKDefines.h>

@class HKDevice;
@class HKObject;
@class HKObjectType;
@class HKQuantity;
@class HKQuantityType;
@class HKQuery;
@class HKSample;
@class HKSampleType;
@class HKSource;
@class HKSourceRevision;
@class HKUnit;
@class HKWorkout;
@class HKWorkoutActivity;
@class HKWorkoutBuilder;
@class HKWorkoutConfiguration;
@class HKWorkoutSession;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0))
@interface HKHealthStore : NSObject
+ (BOOL)isHealthDataAvailable;
- (BOOL)supportsHealthRecords API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
- (HKAuthorizationStatus)authorizationStatusForType:(nonnull HKObjectType *)type;
- (void)requestAuthorizationToShareTypes:(nullable NSSet<HKSampleType *> *)typesToShare readTypes:(nullable NSSet<HKObjectType *> *)typesToRead completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async(swift_private, 3))) __attribute__((swift_async_error(zero_argument, 1)));
- (void)requestPerObjectReadAuthorizationForType:(nonnull HKObjectType *)objectType predicate:(nullable NSPredicate *)predicate completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0));
- (void)getRequestStatusForAuthorizationToShareTypes:(nonnull NSSet<HKSampleType *> *)typesToShare readTypes:(nonnull NSSet<HKObjectType *> *)typesToRead completion:(nonnull void (^)(HKAuthorizationRequestStatus, NSError * _Nullable))completion __attribute__((swift_async_name("statusForAuthorizationRequest(toShare:read:)"))) API_AVAILABLE(ios(12.0), watchos(5.0), macCatalyst(13.0), macos(13.0));
- (void)handleAuthorizationForExtensionWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(ios(9.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
- (nonnull NSDate *)earliestPermittedSampleDate API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (void)getEarliestAuthorizedSampleDateForTypes:(nonnull NSSet<HKObjectType *> *)types completion:(nonnull void (^)(NSDictionary<HKObjectType *,NSDate *> * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(27.0), watchos(27.0), macCatalyst(27.0), macos(27.0), visionos(27.0));
- (void)saveObject:(nonnull HKObject *)object withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)saveObjects:(nonnull NSArray<HKObject *> *)objects withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)deleteObject:(nonnull HKObject *)object withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1)));
- (void)deleteObjects:(nonnull NSArray<HKObject *> *)objects withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (void)deleteObjectsOfType:(nonnull HKObjectType *)objectType predicate:(nonnull NSPredicate *)predicate withCompletion:(nonnull void (^)(BOOL, NSUInteger, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (void)executeQuery:(nonnull HKQuery *)query;
- (void)stopQuery:(nonnull HKQuery *)query;
- (void)splitTotalEnergy:(nonnull HKQuantity *)totalEnergy startDate:(nonnull NSDate *)startDate endDate:(nonnull NSDate *)endDate resultsHandler:(nonnull void (^)(HKQuantity * _Nullable __strong, HKQuantity * _Nullable __strong, NSError * _Nullable))resultsHandler API_DEPRECATED("No longer supported.", ios(9.0, 11.0), watchos(2.0, 4.0));
- (nullable NSDate *)dateOfBirthWithError:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(8.0, 10.0), watchos(2.0, 3.0));
- (nullable NSDateComponents *)dateOfBirthComponentsWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
- (nullable HKBiologicalSexObject *)biologicalSexWithError:(NSError * _Nullable * _Nullable)error;
- (nullable HKBloodTypeObject *)bloodTypeWithError:(NSError * _Nullable * _Nullable)error;
- (nullable HKFitzpatrickSkinTypeObject *)fitzpatrickSkinTypeWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0));
- (nullable HKWheelchairUseObject *)wheelchairUseWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0));
- (nullable HKActivityMoveModeObject *)activityMoveModeWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0));
- (BOOL)getReferenceSex:(nonnull HKReferenceSex *)referenceSex error:(NSError * _Nullable * _Nullable)error __attribute__((swift_private)) API_AVAILABLE(ios(27.3), watchos(27.3), macCatalyst(27.3), macos(27.3), visionos(27.3));
@end

@interface HKHealthStore(HKWorkout)
@property (copy, nullable) void (^workoutSessionMirroringStartHandler)(HKWorkoutSession * _Nonnull) API_AVAILABLE(ios(17.0));
- (void)addSamples:(nonnull NSArray<HKSample *> *)samples toWorkout:(nonnull HKWorkout *)workout completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_name("addSamples(_:to:)"))) __attribute__((swift_async_error(zero_argument, 1))) API_DEPRECATED("No longer supported.", ios(8.0, 17.0), watchos(2.0, 10.0), macCatalyst(13.0, 16.0), macos(13.0, 14.0));
- (void)startWorkoutSession:(nonnull HKWorkoutSession *)workoutSession API_DEPRECATED("No longer supported.", watchos(2.0, 5.0)) API_UNAVAILABLE(ios, macCatalyst, macos);
- (void)endWorkoutSession:(nonnull HKWorkoutSession *)workoutSession API_DEPRECATED("No longer supported.", watchos(2.0, 5.0)) API_UNAVAILABLE(ios, macCatalyst, macos);
- (void)pauseWorkoutSession:(nonnull HKWorkoutSession *)workoutSession API_DEPRECATED("No longer supported.", watchos(3.0, 5.0)) API_UNAVAILABLE(ios);
- (void)resumeWorkoutSession:(nonnull HKWorkoutSession *)workoutSession API_DEPRECATED("No longer supported.", watchos(3.0, 5.0)) API_UNAVAILABLE(ios);
- (void)startWatchAppWithWorkoutConfiguration:(nonnull HKWorkoutConfiguration *)workoutConfiguration completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_async_name("startWatchApp(toHandle:)"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(13.0)) API_UNAVAILABLE(watchos);
- (void)recoverActiveWorkoutSessionWithCompletion:(nonnull void (^)(HKWorkoutSession * _Nullable_result __strong, NSError * _Nullable))completion API_AVAILABLE(ios(26.0), watchos(5.0)) API_UNAVAILABLE(macCatalyst, macos, visionos);
@end

@interface HKHealthStore(HKBackgroundDelivery)
- (void)enableBackgroundDeliveryForType:(nonnull HKObjectType *)type frequency:(HKUpdateFrequency)frequency withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(watchos(8.0), macCatalyst(13.0), macos(13.0));
- (void)disableBackgroundDeliveryForType:(nonnull HKObjectType *)type withCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(watchos(8.0), macCatalyst(13.0), macos(13.0));
- (void)disableAllBackgroundDeliveryWithCompletion:(nonnull void (^)(BOOL, NSError * _Nullable))completion __attribute__((swift_async_error(zero_argument, 1))) API_AVAILABLE(watchos(8.0), macCatalyst(13.0), macos(13.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKUserPreferencesDidChangeNotification API_AVAILABLE(ios(8.2), watchos(2.0), macCatalyst(13.0), macos(13.0));

@interface HKHealthStore(HKUserPreferences)
- (void)preferredUnitsForQuantityTypes:(nonnull NSSet<HKQuantityType *> *)quantityTypes completion:(nonnull void (^)(NSDictionary<HKQuantityType *,HKUnit *> * _Nonnull __strong, NSError * _Nullable))completion API_AVAILABLE(ios(8.2), watchos(2.0), macCatalyst(13.0), macos(13.0));
@end

@interface HKHealthStore(HKRecalibrateEstimates)
- (void)recalibrateEstimatesForSampleType:(nonnull HKSampleType *)sampleType atDate:(nonnull NSDate *)date completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(15.0), watchos(8.0), macCatalyst(15.0), macos(13.0)) __attribute__((swift_async_error(zero_argument, 1))) __attribute__((swift_name("recalibrateEstimates(sampleType:date:completion:)")));
@end

@interface HKHealthStore(HKWorkoutRelationship)
- (void)relateWorkoutEffortSample:(nonnull HKSample *)sample withWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0));
- (void)unrelateWorkoutEffortSample:(nonnull HKSample *)sample fromWorkout:(nonnull HKWorkout *)workout activity:(nullable HKWorkoutActivity *)activity completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0));
@end

#ifdef __cplusplus
}
#endif
