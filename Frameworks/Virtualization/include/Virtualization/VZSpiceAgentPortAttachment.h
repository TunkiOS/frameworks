#pragma once
#include <os/availability.h>
#import <Virtualization/VZSerialPortAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZSpiceAgentPortAttachment : VZSerialPortAttachment
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property BOOL sharesClipboard;
@property (readonly, copy, class) NSString * _Nonnull spiceAgentPortName;
@end

#ifdef __cplusplus
}
#endif
