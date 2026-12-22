#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDisplayConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioGraphicsScanoutConfiguration : VZGraphicsDisplayConfiguration
- (nonnull instancetype)initWithWidthInPixels:(NSInteger)widthInPixels heightInPixels:(NSInteger)heightInPixels __attribute__((objc_designated_initializer));
@property NSInteger widthInPixels;
@property NSInteger heightInPixels;
@end

#ifdef __cplusplus
}
#endif
