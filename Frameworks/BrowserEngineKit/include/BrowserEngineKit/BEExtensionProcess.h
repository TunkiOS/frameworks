#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineKit/BEMacros.h>
#import <xpc/xpc.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.0), macos(26.0)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol BEExtensionProcess <NSObject>
- (void)invalidate;
- (nullable xpc_connection_t)makeLibXPCConnectionError:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
