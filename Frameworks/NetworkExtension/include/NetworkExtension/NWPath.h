#pragma once
#include <os/availability.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum __attribute__((enum_extensibility(open))) NWPathStatus : NSInteger;
typedef enum NWPathStatus NWPathStatus;

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) NWPathStatus : NSInteger {
    NWPathStatusInvalid = 0,
    NWPathStatusSatisfied = 1,
    NWPathStatusUnsatisfied = 2,
    NWPathStatusSatisfiable = 3
};
#else

enum API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos) {
    NWPathStatusInvalid = 0,
    NWPathStatusSatisfied = 1,
    NWPathStatusUnsatisfied = 2,
    NWPathStatusSatisfiable = 3
};
#endif
#ifdef __OBJC__

API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos)
@interface NWPath : NSObject
@property (readonly, nonatomic) NWPathStatus status API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isExpensive, nonatomic) BOOL expensive API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isConstrained, nonatomic) BOOL constrained API_DEPRECATED("No longer supported.", ios(9.0, 18.0), macos(10.11, 15.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
- (BOOL)isEqualToPath:(nonnull NWPath *)path API_DEPRECATED("No longer supported.", macos(10.11, 15.0), ios(9.0, 18.0), tvos(17.0, 18.0), visionos(1.0, 2.0)) API_UNAVAILABLE(watchos);
@end

#else
int (BOOL);
#endif

#ifdef __cplusplus
}
#endif
