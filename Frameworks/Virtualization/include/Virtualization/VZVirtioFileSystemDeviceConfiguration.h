#pragma once
#include <os/availability.h>
#import <Virtualization/VZDirectorySharingDeviceConfiguration.h>

@class VZDirectoryShare;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZVirtioFileSystemDeviceConfiguration : VZDirectorySharingDeviceConfiguration
- (nonnull instancetype)initWithTag:(nonnull NSString *)tag __attribute__((objc_designated_initializer));
+ (BOOL)validateTag:(nonnull NSString *)tag error:(NSError * _Nullable * _Nullable)error;
@property (copy) NSString * _Nonnull tag;
@property (strong, nullable) VZDirectoryShare *share;
@property (readonly, class) NSString *macOSGuestAutomountTag API_AVAILABLE(macos(13.0));
@end

#ifdef __cplusplus
}
#endif
