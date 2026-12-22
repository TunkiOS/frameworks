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

enum __attribute__((swift_private)) CLMonitoringState : NSUInteger {
    CLMonitoringStateUnknown,
    CLMonitoringStateSatisfied,
    CLMonitoringStateUnsatisfied,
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

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitoringEvent : NSObject <NSSecureCoding>
@property (readonly, strong) NSString * _Nonnull identifier;
@property (readonly, strong) __kindof CLCondition * _Nullable refinement;
@property (readonly, nonatomic) CLMonitoringState state;
@property (readonly, strong) NSDate * _Nonnull date;
@property (readonly, nonatomic) BOOL authorizationDenied API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL authorizationDeniedGlobally API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL authorizationRestricted API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL insufficientlyInUse API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL accuracyLimited API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL conditionUnsupported API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL conditionLimitExceeded API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL persistenceUnavailable API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL serviceSessionRequired API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, nonatomic) BOOL authorizationRequestInProgress API_AVAILABLE(ios(18.0), macos(15.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#else
int (id);
int (id);
#endif

#ifdef __cplusplus
}
#endif
