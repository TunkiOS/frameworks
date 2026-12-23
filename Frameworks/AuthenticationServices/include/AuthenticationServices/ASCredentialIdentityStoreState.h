#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a store can do now.
__attribute__((visibility("default"))) API_AVAILABLE(ios(12.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos)
@interface ASCredentialIdentityStoreState : NSObject
/// Always false.
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled;
/// Always false.
@property (readonly, nonatomic) BOOL supportsIncrementalUpdates;
@end

#ifdef __cplusplus
}
#endif
