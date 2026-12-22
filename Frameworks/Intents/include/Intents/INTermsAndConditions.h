#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface INTermsAndConditions : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithLocalizedTermsAndConditionsText:(nonnull NSString *)localizedTermsAndConditionsText privacyPolicyURL:(nullable NSURL *)privacyPolicyURL termsAndConditionsURL:(nullable NSURL *)termsAndConditionsURL __attribute__((objc_designated_initializer));
@property (readonly, atomic) NSString * _Nonnull localizedTermsAndConditionsText;
@property (readonly, atomic, nullable) NSURL *privacyPolicyURL;
@property (readonly, atomic, nullable) NSURL *termsAndConditionsURL;
@end

#ifdef __cplusplus
}
#endif
