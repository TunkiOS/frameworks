#pragma once
#include <os/availability.h>
#include <CoreLocation/CLAvailability.h>
#ifdef __OBJC__

@class CLCondition;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CLMonitoringState : NSUInteger;
typedef enum CLMonitoringState CLMonitoringState;

/// Whether a condition is met.
enum __attribute__((swift_private)) CLMonitoringState : NSUInteger {
    /// It isn't known.
    CLMonitoringStateUnknown,
    /// It is.
    CLMonitoringStateSatisfied,
    /// It isn't.
    CLMonitoringStateUnsatisfied,
    /// It isn't watched.
    CLMonitoringStateUnmonitored API_AVAILABLE(macos(14.2), ios(17.2)) API_UNAVAILABLE(tvos, watchos, visionos)
};
#else
typedef NSUInteger CLMonitoringState;

enum __attribute__((swift_private)) {
    CLMonitoringStateUnknown,
    CLMonitoringStateSatisfied,
    CLMonitoringStateUnsatisfied,
    CLMonitoringStateUnmonitored API_AVAILABLE(macos(14.2), ios(17.2)) API_UNAVAILABLE(tvos, watchos, visionos)
};
#endif
#ifdef __OBJC__

/// Something has become of a condition.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitoringEvent : NSObject <NSSecureCoding>
/// What tells it from others.
@property (readonly, strong) NSString * _Nonnull identifier;
/// Exactly what met it, such as one of several beacons.
@property (readonly, strong) __kindof CLCondition * _Nullable refinement;
/// Whether it is met.
@property (readonly, nonatomic) CLMonitoringState state;
/// When that was found.
@property (readonly, strong) NSDate * _Nonnull date;
/// The user doesn't let the program know where they are.
@property (readonly, nonatomic) BOOL authorizationDenied API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user lets no program know where they are.
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user can't allow it.
@property (readonly, nonatomic) BOOL authorizationRestricted API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The program isn't being used, and may only know it then.
@property (readonly, nonatomic) BOOL insufficientlyInUse API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user only lets the program know roughly.
@property (readonly, nonatomic) BOOL accuracyLimited API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// This device can't watch it.
@property (readonly, nonatomic) BOOL conditionUnsupported API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// Too many are watched already.
@property (readonly, nonatomic) BOOL conditionLimitExceeded API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// What was kept can't be read now.
@property (readonly, nonatomic) BOOL persistenceUnavailable API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The program needs a service session first.
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// The user is being asked.
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#endif

#ifdef __cplusplus
}
#endif
