#pragma once
#include <os/availability.h>
#import <Foundation/NSObject.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Keeps a method registered.
API_UNAVAILABLE(ios, watchos, tvos)
@interface IOBluetoothUserNotification : NSObject
/// Stops calling it.
- (void)unregister;
@end

#ifdef __cplusplus
}
#endif
