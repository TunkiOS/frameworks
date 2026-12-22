#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Network/Network.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos)
@interface AVCustomDeviceRoute : NSObject
@property (readonly, nonatomic, nullable) nw_endpoint_t networkEndpoint API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@property (readonly, nonatomic, nullable) NSUUID *bluetoothIdentifier API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(macos, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
