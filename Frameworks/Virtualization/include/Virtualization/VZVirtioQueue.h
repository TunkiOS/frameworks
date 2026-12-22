#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZVirtioQueueElement;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZVirtioQueue : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable VZVirtioQueueElement *)nextElement;
@property (readonly) uint16_t queueIndex;
@property (readonly) uint16_t queueSize;
@end

#ifdef __cplusplus
}
#endif
