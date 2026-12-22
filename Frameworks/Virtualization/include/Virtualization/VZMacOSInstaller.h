#pragma once
#include <os/availability.h>
#ifndef __x86_64__
#import <Virtualization/VZDefines.h>

@class VZVirtualMachine;
@class VZMacOSRestoreImage;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __x86_64__

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0))
@interface VZMacOSInstaller : NSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithVirtualMachine:(nonnull VZVirtualMachine *)virtualMachine restoreImageURL:(nonnull NSURL *)restoreImageFileURL __attribute__((swift_name("init(virtualMachine:restoringFromImageAt:)"))) __attribute__((objc_designated_initializer));
- (void)installWithCompletionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_private)) __attribute__((swift_async_name("install()")));
@property (readonly) NSProgress * _Nonnull progress;
@property (readonly) VZVirtualMachine * _Nonnull virtualMachine;
@property (readonly) NSURL * _Nonnull restoreImageURL;
@end

#endif

#ifdef __cplusplus
}
#endif
