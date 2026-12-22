#pragma once
#include <os/availability.h>
#import <DeviceDiscoveryExtension/DDCommon.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default")))
@interface DDDiscoverySession : NSObject
- (void)reportEvent:(nonnull DDDeviceEvent *)inEvent;
@end

#ifdef __cplusplus
}
#endif
