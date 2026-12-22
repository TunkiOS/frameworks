#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZSerialPortAttachment;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZSerialPortConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readwrite, strong, nullable) VZSerialPortAttachment *attachment;
@end

#ifdef __cplusplus
}
#endif
