#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASCOSEConstants.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0)) API_UNAVAILABLE(watchos, tvos)
@interface ASAuthorizationPublicKeyCredentialParameters : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithAlgorithm:(ASCOSEAlgorithmIdentifier)algorithm;
@property (readonly, nonatomic) ASCOSEAlgorithmIdentifier algorithm;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
