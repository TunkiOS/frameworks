#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INVisualCodeType.h>

@class INVisualCodeTypeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@interface INGetVisualCodeIntent : INIntent
- (nonnull instancetype)initWithVisualCodeType:(INVisualCodeType)visualCodeType __attribute__((objc_designated_initializer));
@property (readonly, assign, atomic) INVisualCodeType visualCodeType;
@end

@class INGetVisualCodeIntentResponse;

API_DEPRECATED("No longer supported.", ios(11.0, 15.0), watchos(4.0, 8.0)) API_UNAVAILABLE(macos, tvos)
@protocol INGetVisualCodeIntentHandling <NSObject>
- (void)handleGetVisualCode:(nonnull INGetVisualCodeIntent *)intent completion:(nonnull void (^)(INGetVisualCodeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmGetVisualCode:(nonnull INGetVisualCodeIntent *)intent completion:(nonnull void (^)(INGetVisualCodeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveVisualCodeTypeForGetVisualCode:(nonnull INGetVisualCodeIntent *)intent withCompletion:(nonnull void (^)(INVisualCodeTypeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveVisualCodeType(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
