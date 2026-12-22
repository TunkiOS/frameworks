#pragma once
#include <os/availability.h>
#import <Virtualization/VZSerialPortAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioConsolePort : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nullable) NSString *name;
@property (strong, nullable) VZSerialPortAttachment *attachment;
@end

#ifdef __cplusplus
}
#endif
