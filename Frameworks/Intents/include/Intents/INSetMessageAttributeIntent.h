#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INMessageAttribute.h>

@class INMessageAttributeResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INSetMessageAttributeIntent : INIntent
- (nonnull instancetype)initWithIdentifiers:(nullable NSArray<NSString *> *)identifiers attribute:(INMessageAttribute)attribute __attribute__((objc_designated_initializer));
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *identifiers;
@property (readonly, assign, atomic) INMessageAttribute attribute;
@end

@class INSetMessageAttributeIntentResponse;

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol INSetMessageAttributeIntentHandling <NSObject>
- (void)handleSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent completion:(nonnull void (^)(INSetMessageAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent completion:(nonnull void (^)(INSetMessageAttributeIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveAttributeForSetMessageAttribute:(nonnull INSetMessageAttributeIntent *)intent withCompletion:(nonnull void (^)(INMessageAttributeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAttribute(for:with:)")));
@end

#ifdef __cplusplus
}
#endif
