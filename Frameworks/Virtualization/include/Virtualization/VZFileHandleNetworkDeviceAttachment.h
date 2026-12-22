#pragma once
#include <os/availability.h>
#import <Virtualization/VZNetworkDeviceAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZFileHandleNetworkDeviceAttachment : VZNetworkDeviceAttachment
- (nonnull instancetype)initWithFileHandle:(nonnull NSFileHandle *)fileHandle __attribute__((objc_designated_initializer));
@property (readonly, strong) NSFileHandle * _Nonnull fileHandle;
@property (readwrite) NSInteger maximumTransmissionUnit API_AVAILABLE(macos(13.0));
@end

#ifdef __cplusplus
}
#endif
