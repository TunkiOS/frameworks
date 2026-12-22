#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ThreadNetwork/THCredentials.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.3))
@interface THNearbyNetworkCredentials : THCredentials
@property (readonly, assign, nonatomic) BOOL isForPreferredNetwork;
@end

#ifdef __cplusplus
}
#endif
