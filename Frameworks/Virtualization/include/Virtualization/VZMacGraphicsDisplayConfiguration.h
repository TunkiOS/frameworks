#pragma once
#include <os/availability.h>
#import <Virtualization/VZGraphicsDisplayConfiguration.h>

@class NSScreen;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacGraphicsDisplayConfiguration : VZGraphicsDisplayConfiguration
- (nonnull instancetype)initWithWidthInPixels:(NSInteger)widthInPixels heightInPixels:(NSInteger)heightInPixels pixelsPerInch:(NSInteger)pixelsPerInch __attribute__((objc_designated_initializer));
- (nonnull instancetype)initForScreen:(nonnull NSScreen *)screen sizeInPoints:(NSSize)sizeInPoints __attribute__((swift_name("init(for:sizeInPoints:)")));
@property NSInteger widthInPixels;
@property NSInteger heightInPixels;
@property NSInteger pixelsPerInch;
@property BOOL enableHDR API_AVAILABLE(macos(27.3));
@end

#ifdef __cplusplus
}
#endif
