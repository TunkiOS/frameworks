#pragma once
#include <os/availability.h>
#import <Network/Network.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0))
@interface NSURLSessionConfiguration(Network)
/// The proxies for the connections of the session.
@property (copy) NSArray<nw_proxy_config_t> *proxyConfigurations __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
