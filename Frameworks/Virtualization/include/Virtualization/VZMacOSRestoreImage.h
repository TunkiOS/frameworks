#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDefines.h>

@class VZMacOSConfigurationRequirements;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacOSRestoreImage : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (void)loadFileURL:(nonnull NSURL *)fileURL completionHandler:(nonnull void (^)(VZMacOSRestoreImage * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("image(from:)")));
+ (void)fetchLatestSupportedWithCompletionHandler:(nonnull void (^)(VZMacOSRestoreImage * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("getter:latestSupported()")));
@property (readonly, getter=isSupported) BOOL supported API_AVAILABLE(macos(13.0));
@property (readonly, copy) NSURL * _Nonnull URL;
@property (readonly, copy) NSString * _Nonnull buildVersion;
@property (readonly) NSOperatingSystemVersion operatingSystemVersion;
@property (readonly, copy, nullable) VZMacOSConfigurationRequirements *mostFeaturefulSupportedConfiguration;
@end

#endif

#ifdef __cplusplus
}
#endif
