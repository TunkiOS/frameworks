#pragma once
#include <os/availability.h>
#import <AuthenticationServices/ASFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface ASAccountAuthenticationModificationRequest : NSObject
@end

#ifdef __cplusplus
}
#endif
