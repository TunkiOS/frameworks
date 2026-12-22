#pragma once
#include <os/availability.h>
#import <NetworkExtension/NEFilterDataProvider.h>

@class NENetworkRule;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos)
@interface NEFilterRule : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)initWithNetworkRule:(nonnull NENetworkRule *)networkRule action:(NEFilterAction)action API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, watchos, tvos);
@property (readonly, copy) NENetworkRule *networkRule API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly) NEFilterAction action API_AVAILABLE(macos(10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
