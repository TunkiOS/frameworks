#pragma once
#include <os/availability.h>
#import <Intents/INIntentResponse.h>

@class INCallRecord;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INAnswerCallIntentResponseCode : NSInteger;
typedef enum INAnswerCallIntentResponseCode INAnswerCallIntentResponseCode;

enum API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos) INAnswerCallIntentResponseCode : NSInteger {
    INAnswerCallIntentResponseCodeUnspecified = 0,
    INAnswerCallIntentResponseCodeReady,
    INAnswerCallIntentResponseCodeContinueInApp,
    INAnswerCallIntentResponseCodeInProgress,
    INAnswerCallIntentResponseCodeSuccess,
    INAnswerCallIntentResponseCodeFailure,
    INAnswerCallIntentResponseCodeFailureRequiringAppLaunch
};

API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INAnswerCallIntentResponse : INIntentResponse
- (nonnull id)init __attribute__((unavailable));
- (nonnull instancetype)initWithCode:(INAnswerCallIntentResponseCode)code userActivity:(nullable NSUserActivity *)userActivity __attribute__((objc_designated_initializer));
@property (readonly, atomic) INAnswerCallIntentResponseCode code;
@property (readwrite, copy, atomic, nullable) NSArray<INCallRecord *> *callRecords;
@end

#ifdef __cplusplus
}
#endif
