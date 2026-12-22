#pragma once
#include <os/availability.h>
#import <Virtualization/VZDirectorySharingDevice.h>

@class VZDirectoryShare;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZVirtioFileSystemDevice : VZDirectorySharingDevice
@property (readonly, copy) NSString * _Nonnull tag;
@property (strong, nullable) VZDirectoryShare *share;
@end

#ifdef __cplusplus
}
#endif
