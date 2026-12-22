#pragma once
#include <os/availability.h>
#import <GameController/GCExtern.h>
#import <GameController/GCColor.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The light of a device.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceLight : NSObject
/// Its color.
@property (copy, nonatomic) GCColor * _Nonnull color;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
