#pragma once
#include <os/availability.h>
#import <Virtualization/VZConsolePortConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZVirtioConsolePortConfiguration : VZConsolePortConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (copy, nullable) NSString *name;
@property BOOL isConsole;
@end

#ifdef __cplusplus
}
#endif
