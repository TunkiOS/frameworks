#pragma once
#include <os/availability.h>
#import <CoreMotion/CMAvailability.h>
#import <CoreMotion/CMAuthorization.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos, visionos)
@interface CMDyskineticSymptomResult : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
@property (readonly, copy, nonatomic) NSDate * _Nonnull endDate;
@property (readonly, nonatomic) float percentUnlikely;
@property (readonly, nonatomic) float percentLikely;
@end

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface CMTremorResult : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSDate * _Nonnull startDate;
@property (readonly, copy, nonatomic) NSDate * _Nonnull endDate;
@property (readonly, nonatomic) float percentUnknown;
@property (readonly, nonatomic) float percentNone;
@property (readonly, nonatomic) float percentSlight;
@property (readonly, nonatomic) float percentMild;
@property (readonly, nonatomic) float percentModerate;
@property (readonly, nonatomic) float percentStrong;
@end

typedef void (^CMDyskineticSymptomResultHandler)(NSArray<CMDyskineticSymptomResult *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos);
typedef void (^CMTremorResultHandler)(NSArray<CMTremorResult *> * _Nonnull __strong, NSError * _Nullable) API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos);

API_AVAILABLE(watchos(5.0)) API_UNAVAILABLE(ios, macos, tvos)
@interface CMMovementDisorderManager : NSObject
+ (BOOL)isAvailable;
+ (NSString * _Nullable)version;
+ (CMAuthorizationStatus)authorizationStatus;
- (void)monitorKinesiasForDuration:(NSTimeInterval)duration;
- (void)queryDyskineticSymptomFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate withHandler:(nonnull CMDyskineticSymptomResultHandler)handler;
- (void)queryTremorFromDate:(nonnull NSDate *)fromDate toDate:(nonnull NSDate *)toDate withHandler:(nonnull CMTremorResultHandler)handler;
- (NSDate * _Nullable)lastProcessedDate;
- (NSDate * _Nullable)monitorKinesiasExpirationDate;
@end

#ifdef __cplusplus
}
#endif
