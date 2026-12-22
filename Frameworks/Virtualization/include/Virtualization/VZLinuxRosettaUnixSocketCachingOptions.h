#pragma once
#include <os/availability.h>
#import <Virtualization/VZLinuxRosettaCachingOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0)) __attribute__((swift_private))
@interface VZLinuxRosettaUnixSocketCachingOptions : VZLinuxRosettaCachingOptions
- (nullable instancetype)initWithPath:(nonnull NSString *)path error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
- (nonnull instancetype)init;
@property (readonly, copy) NSString * _Nonnull path;
@property (readonly, class) NSUInteger maximumPathLength;
@end

#endif

#ifdef __cplusplus
}
#endif
