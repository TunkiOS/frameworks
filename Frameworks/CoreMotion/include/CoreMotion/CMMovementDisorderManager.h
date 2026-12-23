#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// How likely involuntary movements were during a time.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos, visionos)
@interface CMDyskineticSymptomResult : NSObject <NSCopying, NSSecureCoding>
/// When it began.
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
/// When it ended.
@property (readonly, copy, nonatomic) NSDate * _Nonnull endDate;
/// How much of the time they weren't likely, from 0 to 1.
@property (readonly, nonatomic) float percentUnlikely;
/// How much of the time they were likely, from 0 to 1.
@property (readonly, nonatomic) float percentLikely;
@end

/// How strong tremors were during a time.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface CMTremorResult : NSObject <NSCopying, NSSecureCoding>
/// When it began.
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
/// When it ended.
@property (readonly, copy, nonatomic) NSDate * _Nonnull endDate;
/// How much of the time it isn't known, from 0 to 1.
@property (readonly, nonatomic) float percentUnknown;
/// How much of the time there were none.
@property (readonly, nonatomic) float percentNone;
/// How much of the time they were slight.
@property (readonly, nonatomic) float percentSlight;
/// How much of the time they were mild.
@property (readonly, nonatomic) float percentMild;
/// How much of the time they were moderate.
@property (readonly, nonatomic) float percentModerate;
/// How much of the time they were strong.
@property (readonly, nonatomic) float percentStrong;
@end

/// Gets how likely involuntary movements were.
typedef void (^CMDyskineticSymptomResultHandler)(NSArray<CMDyskineticSymptomResult *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos);
/// Gets how strong tremors were.
typedef void (^CMTremorResultHandler)(NSArray<CMTremorResult *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos);

/// Watches for the movements of people with Parkinson's disease.
API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos)
@interface CMMovementDisorderManager : NSObject
/// Whether this device can.
+ (BOOL)isAvailable;
/// The version of how it is done.
+ (NSString * _Nullable)version;
/// Whether the user lets the program have this data.
+ (CMAuthorizationStatus)authorizationStatus;
/// Watches for some seconds.
- (void)monitorKinesiasForDuration:(NSTimeInterval)duration;
/// Finds involuntary movements between two dates.
- (void)queryDyskineticSymptomFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate withHandler:(nonnull CMDyskineticSymptomResultHandler)handler;
/// Finds tremors between two dates.
- (void)queryTremorFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate withHandler:(nonnull CMTremorResultHandler)handler;
/// Up to when the results are ready.
- (NSDate * _Nullable)lastProcessedDate;
/// Until when it is watching.
- (NSDate * _Nullable)monitorKinesiasExpirationDate;
@end

#ifdef __cplusplus
}
#endif
