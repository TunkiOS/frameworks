#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothUserNotification : NSObject
- (void)unregister;
@end

#ifdef __cplusplus
}
#endif
