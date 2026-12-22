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

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INIntent : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, atomic, nullable) NSString *identifier;
@property (readonly, copy, atomic, nullable) NSString *intentDescription API_AVAILABLE(ios(11.0), watchos(4.0));
@property (readwrite, copy, atomic, nullable) NSString *suggestedInvocationPhrase API_AVAILABLE(ios(12.0), watchos(5.0));
@property (assign, readwrite, atomic) INShortcutAvailabilityOptions shortcutAvailability API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
@property (copy, nonatomic, nullable) INIntentDonationMetadata *donationMetadata API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0));
- (void)setImage:(INImage * _Nullable)image forParameterNamed:(nonnull NSString *)parameterName API_AVAILABLE(ios(12.0), watchos(5.0)) __attribute__((swift_private));
- (INImage * _Nullable)imageForParameterNamed:(nonnull NSString *)parameterName API_AVAILABLE(ios(12.0), watchos(5.0)) __attribute__((swift_private));
- (INImage * _Nullable)keyImage;
@end

#ifdef __cplusplus
}
#endif
