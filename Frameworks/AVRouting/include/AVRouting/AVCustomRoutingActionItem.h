#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVCustomRoutingActionItem : NSObject
@property (copy, nonatomic) UTType *type API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (copy, nonatomic, nullable) NSString *overrideTitle API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
