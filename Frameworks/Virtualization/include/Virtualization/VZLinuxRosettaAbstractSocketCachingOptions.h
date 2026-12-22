#pragma once
#include <os/availability.h>
#import <Virtualization/VZLinuxRosettaCachingOptions.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(14.0)) __attribute__((swift_private))
@interface VZLinuxRosettaAbstractSocketCachingOptions : VZLinuxRosettaCachingOptions
- (nullable instancetype)initWithName:(nonnull NSString *)name error:(NSError * _Nullable * _Nullable)error __attribute__((objc_designated_initializer));
@property (readonly, copy) NSString * _Nonnull name;
@property (readonly, class) NSUInteger maximumNameLength;
@end

#endif

#ifdef __cplusplus
}
#endif
