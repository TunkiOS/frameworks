#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>
#import <Virtualization/VZVirtioConsolePort.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioConsolePortArray : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nullable VZVirtioConsolePort *)objectAtIndexedSubscript:(NSUInteger)portIndex;
@property (readonly) uint32_t maximumPortCount;
@end

#ifdef __cplusplus
}
#endif
