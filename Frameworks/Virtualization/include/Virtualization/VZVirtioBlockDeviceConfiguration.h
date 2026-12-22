#pragma once
#include <os/availability.h>
#import <Virtualization/VZStorageDeviceConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioBlockDeviceConfiguration : VZStorageDeviceConfiguration
- (nonnull instancetype)initWithAttachment:(nonnull VZStorageDeviceAttachment *)attachment __attribute__((objc_designated_initializer));
+ (BOOL)validateBlockDeviceIdentifier:(nonnull NSString *)blockDeviceIdentifier error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(12.3));
@property (copy) NSString *blockDeviceIdentifier API_AVAILABLE(macos(12.3));
@end

#ifdef __cplusplus
}
#endif
