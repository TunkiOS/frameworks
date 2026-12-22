#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineKit/BEMacros.h>
#import <BrowserEngineKit/BEExtensionProcess.h>
#import <xpc/xpc.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) API_AVAILABLE(macos(14.3), ios(17.4)) API_UNAVAILABLE(watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEWebContentProcess : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (void)webContentProcessWithInterruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BEWebContentProcess * _Nullable __strong, NSError * _Nullable))completion;
+ (void)webContentProcessWithBundleID:(nonnull NSString *)bundleID interruptionHandler:(nonnull void (^)(void))interruptionHandler completion:(nonnull void (^)(BEWebContentProcess * _Nullable __strong, NSError * _Nullable))completion API_AVAILABLE(ios(18.2));
- (void)invalidate;
- (nullable xpc_connection_t)makeLibXPCConnectionError:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(ios(17.4), macos(14.3)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface BEWebContentProcess(BEExtensionProcessConformance) <BEExtensionProcess>
@end

#ifdef __cplusplus
}
#endif
