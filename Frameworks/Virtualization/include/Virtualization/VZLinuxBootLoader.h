#pragma once
#include <os/availability.h>
#import <Virtualization/VZBootLoader.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZLinuxBootLoader : VZBootLoader
- (nonnull instancetype)initWithKernelURL:(nonnull NSURL *)kernelURL __attribute__((objc_designated_initializer));
@property (copy) NSURL * _Nonnull kernelURL;
@property (copy) NSString * _Nonnull commandLine;
@property (copy, nullable) NSURL *initialRamdiskURL;
@end

#ifdef __cplusplus
}
#endif
