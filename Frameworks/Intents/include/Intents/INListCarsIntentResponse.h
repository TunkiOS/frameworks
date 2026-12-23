#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCar;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INListCarsIntentResponseCode : NSInteger;
typedef enum INListCarsIntentResponseCode INListCarsIntentResponseCode;

/// What can become of a request to list cars.
enum API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos) INListCarsIntentResponseCode : NSInteger {
    /// Nothing was said.
    INListCarsIntentResponseCodeUnspecified = 0,
    /// It can be done.
    INListCarsIntentResponseCodeReady,
    /// It is being done.
    INListCarsIntentResponseCodeInProgress,
    /// It was done.
    INListCarsIntentResponseCodeSuccess,
    /// It failed.
    INListCarsIntentResponseCodeFailure,
    /// It failed, and the app has to be opened.
    INListCarsIntentResponseCodeFailureRequiringAppLaunch
};

/// The answer to a request to list cars.
API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos)
@interface INListCarsIntentResponse : INIntentResponse
/// Makes one with nothing in it.
- (nonnull id)init __attribute__((unavailable));
/// Makes one, with what the app opens with if it has to.
- (nonnull instancetype)initWithCode:(INListCarsIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
/// What has become of the request.
@property (readonly, atomic) INListCarsIntentResponseCode code;
/// The cars.
@property (readwrite, copy, atomic, nullable) NSArray<INCar *> *cars;
@end

#ifdef __cplusplus
}
#endif
