#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSModuleIdentity.h>
#import <FSKit/FSResource.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSClient : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, class) FSClient *sharedInstance NS_SWIFT_NAME(shared) __attribute__((swift_name("shared")));
- (void)fetchInstalledExtensionsWithCompletionHandler:(nonnull void (^)(NSArray<FSModuleIdentity *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_async_name("getter:installedExtensions()")));
- (void)mountSingleVolumeForResource:(nonnull FSResource *)resource bundleID:(nonnull NSString *)bundleID options:(nonnull NSArray<NSString *> *)options completionHandler:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("mountSingleVolume(resource:bundleID:options:completionHandler:)")));
- (BOOL)openFileSystemExtensionsSettings API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
