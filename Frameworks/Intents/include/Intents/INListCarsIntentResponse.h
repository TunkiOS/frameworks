#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCar;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INListCarsIntentResponseCode : NSInteger;
typedef enum INListCarsIntentResponseCode INListCarsIntentResponseCode;

enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INListCarsIntentResponseCode : NSInteger {
    INListCarsIntentResponseCodeUnspecified = 0,
    INListCarsIntentResponseCodeReady,
    INListCarsIntentResponseCodeInProgress,
    INListCarsIntentResponseCodeSuccess,
    INListCarsIntentResponseCodeFailure,
    INListCarsIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INListCarsIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INListCarsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INListCarsIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INCar *> *cars;
@end

#ifdef __cplusplus
}
#endif
