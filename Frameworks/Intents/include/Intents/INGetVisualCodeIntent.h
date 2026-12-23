#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INVisualCodeType.h>

@class INVisualCodeTypeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to get visual code.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INGetVisualCodeIntent : INIntent
/// Makes one with its visual code type.
- (nonnull instancetype)initWithVisualCodeType:(INVisualCodeType)visualCodeType __attribute__((objc_designated_initializer));
/// The visual code type.
@property (readonly, assign, atomic) INVisualCodeType visualCodeType;
@end

@class INGetVisualCodeIntentResponse;

/// Something that can get visual code.
API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INGetVisualCodeIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleGetVisualCode:(nonnull INGetVisualCodeIntent *)intent completion:(nonnull void (^)(INGetVisualCodeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmGetVisualCode:(nonnull INGetVisualCodeIntent *)intent completion:(nonnull void (^)(INGetVisualCodeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the visual code type, and calls the block with what the app makes of it.
- (void)resolveVisualCodeTypeForGetVisualCode:(nonnull INGetVisualCodeIntent *)intent withCompletion:(nonnull void (^)(INVisualCodeTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveVisualCodeType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
