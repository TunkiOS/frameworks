#pragma once
#include <os/availability.h>
#import <Virtualization/VZBootLoader.h>
#import <Virtualization/VZEFIVariableStore.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(13.0))
@interface VZEFIBootLoader : VZBootLoader
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
@property (strong, nullable) VZEFIVariableStore *variableStore;
@end

#ifdef __cplusplus
}
#endif
