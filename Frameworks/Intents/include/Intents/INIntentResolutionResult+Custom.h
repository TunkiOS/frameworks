#pragma once
#include <os/availability.h>
#import <Intents/INIntentResolutionResult.h>

/// For the results of an app's own requests.
@interface INIntentResolutionResult(Custom)
/// It can't be used, for a reason of the app's own.
+ (nonnull instancetype)unsupportedWithReason:(NSInteger)reason __attribute__((swift_private)) API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0), tvos(14.0));
/// It may be this item. The user is asked, for a reason.
+ (nonnull instancetype)confirmationRequiredWithItemToConfirm:(nonnull id)itemToConfirm forReason:(NSInteger)reason __attribute__((swift_private)) API_AVAILABLE(ios(13.0), macos(11.0), watchos(6.0), tvos(14.0));
@end
