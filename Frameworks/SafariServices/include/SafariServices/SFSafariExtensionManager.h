#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>

@class SFSafariExtensionState;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariExtensionManager : NSObject
+ (void)getStateOfSafariExtensionWithIdentifier:(nonnull NSString *)identifier completionHandler:(nonnull void (^)(SFSafariExtensionState * _Nullable __strong, NSError * _Nullable))completionHandler;
@end

#endif

#ifdef __cplusplus
}
#endif
