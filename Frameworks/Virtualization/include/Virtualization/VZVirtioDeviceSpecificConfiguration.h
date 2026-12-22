#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0))
@interface VZVirtioDeviceSpecificConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithConfigurationData:(nonnull NSData *)configurationData __attribute__((objc_designated_initializer));
@property (readonly, copy) NSData * _Nonnull configurationData;
@end

#ifdef __cplusplus
}
#endif
