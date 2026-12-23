#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/INShortcutAvailabilityOptions.h>

@class INImage;
@class INParameter;
@class INParameterImage;
@class INIntentDonationMetadata;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to an app. The subclasses are the kinds.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntent : NSObject <NSCopying, NSSecureCoding>
/// What tells it from others.
@property (readonly, copy, atomic, nullable) NSString *identifier;
/// The intent description.
@property (readonly, copy, atomic, nullable) NSString *intentDescription API_AVAILABLE(ios(11.0), watchos(4.0));
/// The suggested invocation phrase.
@property (readwrite, copy, atomic, nullable) NSString *suggestedInvocationPhrase API_AVAILABLE(ios(12.0), watchos(5.0));
/// The shortcut availability.
@property (assign, readwrite, atomic) INShortcutAvailabilityOptions shortcutAvailability API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The donation metadata.
@property (copy, nonatomic, nullable) INIntentDonationMetadata *donationMetadata API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
/// Sets the image for a value.
- (void)setImage:(INImage * _Nullable)image forParameterNamed:(nonnull NSString *)parameterName API_AVAILABLE(ios(12.0), watchos(5.0)) __attribute__((swift_private));
/// The image for a value, or nil.
- (INImage * _Nullable)imageForParameterNamed:(nonnull NSString *)parameterName API_AVAILABLE(ios(12.0), watchos(5.0)) __attribute__((swift_private));
/// The image that says the most.
- (INImage * _Nullable)keyImage;
@end

#ifdef __cplusplus
}
#endif
