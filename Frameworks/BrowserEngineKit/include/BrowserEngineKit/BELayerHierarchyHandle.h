#pragma once
#include <os/availability.h>
#import <BrowserEngineKit/BEMacros.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default"))) __attribute__((objc_subclassing_restricted)) __attribute__((swift_name("LayerHierarchyHandle")))
@interface BELayerHierarchyHandle : NSObject <NSSecureCoding>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nullable BELayerHierarchyHandle *)handleWithPort:(mach_port_t)port data:(nonnull NSData *)data error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("init(port:data:)"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);
- (void)encodeWithBlock:(nonnull void (^)(mach_port_t, NSData * _Nonnull))block __attribute__((swift_name("encode(_:)"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(macos, watchos, tvos, visionos);
@end

#ifdef __cplusplus
}
#endif
