#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
#import <JavaRuntimeSupport/JRSDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@protocol JRSRemoteLayer
@property (readonly) uint32_t layerID API_UNAVAILABLE(ios);
@end

API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface CALayer(JavaRuntimeSupport)
- (NSObject<JRSRemoteLayer> *)createRemoteLayerBoundTo:(mach_port_t)serverPort __attribute__((ns_returns_retained)) API_UNAVAILABLE(ios);
- (void)hostRemoteLayer:(uint32_t)layerID API_UNAVAILABLE(ios);
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.10, 11.0)) API_UNAVAILABLE(ios)
@interface JRSRenderServer : NSObject
+ (mach_port_t)startRenderServer API_UNAVAILABLE(ios);
+ (NSString *)sendRenderServer:(mach_port_t)serverPort API_UNAVAILABLE(ios);
+ (mach_port_t)recieveRenderServer:(NSString *)serverName API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
