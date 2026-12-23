#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMessageAttribute.h>

@class INMessageAttributeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to set message attribute.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetMessageAttributeIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers attribute:(INMessageAttribute)attribute __attribute__((objc_designated_initializer));
/// The identifiers.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *identifiers;
/// The attribute.
@property (readonly, assign, atomic) INMessageAttribute attribute;
@end

@class INSetMessageAttributeIntentResponse;

/// Something that can set message attribute.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetMessageAttributeIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent completion:(nonnull void (^)(INSetMessageAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent completion:(nonnull void (^)(INSetMessageAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the attribute, and calls the block with what the app makes of it.
- (void)resolveAttributeForSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent withCompletion:(nonnull void (^)(INMessageAttributeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAttribute(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
