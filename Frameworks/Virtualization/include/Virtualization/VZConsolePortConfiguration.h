#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZSerialPortAttachment;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZConsolePortConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (strong, nullable) VZSerialPortAttachment *attachment;
@end

#ifdef __cplusplus
}
#endif
