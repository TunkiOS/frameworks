#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INCallAudioRoute.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@interface INAnswerCallIntent : INIntent
- (nonnull instancetype)initWithAudioRoute:(INCallAudioRoute)audioRoute callIdentifier:(nullable NSString *)callIdentifier __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(16.2), watchos(9.2), macos(13.1));
@property (readonly, assign, atomic) INCallAudioRoute audioRoute API_UNAVAILABLE(tvos);
@property (readonly, copy, atomic, nullable) NSString *callIdentifier API_UNAVAILABLE(tvos);
@end

@class INAnswerCallIntentResponse;

API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2)) API_UNAVAILABLE(tvos)
@protocol INAnswerCallIntentHandling <NSObject>
- (void)handleAnswerCall:(nonnull INAnswerCallIntent *)intent completion:(nonnull void (^)(INAnswerCallIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmAnswerCall:(nonnull INAnswerCallIntent *)intent completion:(nonnull void (^)(INAnswerCallIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif
