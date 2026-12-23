#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INDailyRoutineSituation : NSInteger;
typedef enum INDailyRoutineSituation INDailyRoutineSituation;

/// What the user can be doing.
enum __attribute__((swift_name("INDailyRoutineRelevanceProvider.Situation"))) API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos) INDailyRoutineSituation : NSInteger {
    /// Morning.
    INDailyRoutineSituationMorning,
    /// Evening.
    INDailyRoutineSituationEvening,
    /// Home.
    INDailyRoutineSituationHome,
    /// Work.
    INDailyRoutineSituationWork,
    /// School.
    INDailyRoutineSituationSchool,
    /// Gym.
    INDailyRoutineSituationGym,
    /// Commute.
    INDailyRoutineSituationCommute API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    /// Headphones connected.
    INDailyRoutineSituationHeadphonesConnected API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    /// Active workout.
    INDailyRoutineSituationActiveWorkout API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos),
    /// Physical activity incomplete.
    INDailyRoutineSituationPhysicalActivityIncomplete API_AVAILABLE(ios(13.0), watchos(6.0)) API_UNAVAILABLE(macos)
};

/// Says when something is useful. The subclasses are the kinds.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INRelevanceProvider : NSObject <NSCopying, NSSecureCoding>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
@end

/// Says by date when something is useful.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDateRelevanceProvider : INRelevanceProvider
/// When it starts.
@property (readonly, copy, atomic) NSDate * _Nonnull startDate;
/// When it ends, or nil.
@property (readonly, copy, atomic, nullable) NSDate *endDate;
/// Makes one from the given parts.
- (nonnull instancetype)initWithStartDate:(nonnull NSDate *)startDate endDate:(nullable NSDate *)endDate __attribute__((objc_designated_initializer));
@end

/// Says by location when something is useful.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INLocationRelevanceProvider : INRelevanceProvider
/// The region.
@property (readonly, copy, atomic) CLRegion * _Nonnull region;
/// Makes one with its region.
- (nonnull instancetype)initWithRegion:(nonnull CLRegion *)region __attribute__((objc_designated_initializer));
@end

/// Says by daily routine when something is useful.
API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos, tvos)
@interface INDailyRoutineRelevanceProvider : INRelevanceProvider
/// The situation.
@property (readonly, atomic) INDailyRoutineSituation situation;
/// Makes one with its situation.
- (nonnull instancetype)initWithSituation:(INDailyRoutineSituation)situation __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
