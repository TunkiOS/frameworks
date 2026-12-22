#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@interface INUnsendMessagesIntent : INIntent
- (nonnull instancetype)initWithMessageIdentifiers:(nullable NSArray<NSString *> *)messageIdentifiers __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *messageIdentifiers;
@end

@class INUnsendMessagesIntentResponse;

API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0)) API_UNAVAILABLE(tvos)
@protocol INUnsendMessagesIntentHandling <NSObject>
- (void)handleUnsendMessages:(nonnull INUnsendMessagesIntent *)intent completion:(nonnull void (^)(INUnsendMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmUnsendMessages:(nonnull INUnsendMessagesIntent *)intent completion:(nonnull void (^)(INUnsendMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
@end

#ifdef __cplusplus
}
#endif
