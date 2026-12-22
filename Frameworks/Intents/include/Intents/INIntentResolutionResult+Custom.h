#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

@interface INIntentResolutionResult(Custom)
+ (nonnull instancetype)unsupportedWithReason:(NSInteger)reason __attribute__((swift_private)) API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0), tvos(14.0));
+ (nonnull instancetype)confirmationRequiredWithItemToConfirm:(nonnull id)itemToConfirm forReason:(NSInteger)reason __attribute__((swift_private)) API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0), tvos(14.0));
@end
