#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <IdentityLookup/ILBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.0), macCatalyst(16.0)) API_UNAVAILABLE(tvos, macos, watchos)
@interface ILMessageFilterCapabilitiesQueryRequest : NSObject <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
