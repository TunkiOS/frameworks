#pragma once
#include <os/availability.h>
#import <Virtualization/VZDirectoryShare.h>

@class VZSharedDirectory;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMultipleDirectoryShare : VZDirectoryShare
- (nonnull instancetype)init;
- (nonnull instancetype)initWithDirectories:(nonnull NSDictionary<NSString *,VZSharedDirectory *> *)directories __attribute__((objc_designated_initializer));
@property (readonly, copy) NSDictionary<NSString *,VZSharedDirectory *> * _Nonnull directories;
+ (BOOL)validateName:(nonnull NSString *)name error:(NSError * _Nullable * _Nullable)error;
+ (nullable NSString *)canonicalizedNameFromName:(nonnull NSString *)name __attribute__((swift_name("canonicalizedName(from:)")));
@end

#ifdef __cplusplus
}
#endif
