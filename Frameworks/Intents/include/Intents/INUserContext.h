#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(13.0), watchos(6.0), tvos(14.0)) API_UNAVAILABLE(macos)
@interface INUserContext : NSObject <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
- (void)becomeCurrent;
@end

#ifdef __cplusplus
}
#endif
