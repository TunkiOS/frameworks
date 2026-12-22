#pragma once
#include <os/availability.h>
#import <Virtualization/VZDiskSynchronizationMode.h>
#import <Virtualization/VZStorageDeviceAttachment.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZDiskBlockDeviceStorageDeviceAttachment : VZStorageDeviceAttachment
- (nullable instancetype)initWithFileHandle:(nonnull NSFileHandle *)fileHandle readOnly:(BOOL)readOnly synchronizationMode:(VZDiskSynchronizationMode)synchronizationMode error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@property (readonly, strong) NSFileHandle * _Nonnull fileHandle;
@property (readonly, getter=isReadOnly) BOOL readOnly;
@property (readonly) VZDiskSynchronizationMode synchronizationMode;
@end

#ifdef __cplusplus
}
#endif
