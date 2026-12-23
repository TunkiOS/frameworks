#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What the user agrees to.
API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INTermsAndConditions : NSObject <NSSecureCoding, NSCopying>
/// Makes one from the given parts.
- (nonnull instancetype)initWithLocalizedTermsAndConditionsText:(nonnull NSString *)localizedTermsAndConditionsText privacyPolicyURL:(nullable NSURL *)privacyPolicyURL termsAndConditionsURL:(nullable NSURL *)termsAndConditionsURL __attribute__((objc_designated_initializer));
/// The localized terms and conditions text.
@property (readonly, atomic) NSString * _Nonnull localizedTermsAndConditionsText;
/// The privacy policy URL.
@property (readonly, atomic, nullable) NSURL *privacyPolicyURL;
/// The terms and conditions URL.
@property (readonly, atomic, nullable) NSURL *termsAndConditionsURL;
@end

#ifdef __cplusplus
}
#endif
