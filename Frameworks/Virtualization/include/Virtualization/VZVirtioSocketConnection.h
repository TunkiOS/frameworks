#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioSocketConnection : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) uint32_t destinationPort;
@property (readonly) uint32_t sourcePort;
@property (readonly) int fileDescriptor;
- (void)close;
@end

#ifdef __cplusplus
}
#endif
