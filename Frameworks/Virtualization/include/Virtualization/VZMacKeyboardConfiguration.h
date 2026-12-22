#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZKeyboardConfiguration.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0))
@interface VZMacKeyboardConfiguration : VZKeyboardConfiguration
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@end

#endif

#ifdef __cplusplus
}
#endif
