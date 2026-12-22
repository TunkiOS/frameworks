#pragma once
#include <os/availability.h>
#import <Virtualization/VZDirectoryShare.h>

@class VZSharedDirectory;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZSingleDirectoryShare : VZDirectoryShare
- (nonnull instancetype)initWithDirectory:(nonnull VZSharedDirectory *)directory __attribute__((objc_designated_initializer));
@property (readonly, strong) VZSharedDirectory * _Nonnull directory;
@end

#ifdef __cplusplus
}
#endif
