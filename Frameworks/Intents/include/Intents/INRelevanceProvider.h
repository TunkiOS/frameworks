#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDailyRoutineSituation : NSInteger;
typedef enum INDailyRoutineSituation INDailyRoutineSituation;

enum __attribute__((swift_name("INDailyRoutineRelevanceProvider.Situation"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INDailyRoutineSituation : NSInteger {
    INDailyRoutineSituationMorning,
    INDailyRoutineSituationEvening,
    INDailyRoutineSituationHome,
    INDailyRoutineSituationWork,
    INDailyRoutineSituationSchool,
    INDailyRoutineSituationGym,
    INDailyRoutineSituationCommute API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    INDailyRoutineSituationHeadphonesConnected API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    INDailyRoutineSituationActiveWorkout API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    INDailyRoutineSituationPhysicalActivityIncomplete API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos)
};

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INRelevanceProvider : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDateRelevanceProvider : INRelevanceProvider
@property (readonly, copy, atomic) NSDate * _Nonnull startDate;
@property (readonly, copy, atomic, nullable) NSDate *endDate;
- (nonnull instancetype)initWithStartDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INLocationRelevanceProvider : INRelevanceProvider
@property (readonly, copy, atomic) CLRegion * _Nonnull region;
- (nonnull instancetype)initWithRegion:(nonnull CLRegion *)region __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDailyRoutineRelevanceProvider : INRelevanceProvider
@property (readonly, atomic) INDailyRoutineSituation situation;
- (nonnull instancetype)initWithSituation:(INDailyRoutineSituation)situation __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
