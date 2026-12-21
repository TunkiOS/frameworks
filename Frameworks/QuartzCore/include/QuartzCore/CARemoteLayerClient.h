#pragma once
#import <TargetConditionals.h>
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>
#import <mach/mach.h>

NS_ASSUME_NONNULL_BEGIN

/// A client that supplies a layer tree to a remote layer server.
API_AVAILABLE(macos(10.7), macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface CARemoteLayerClient : NSObject
{
@private
  id _impl;
}
/// Creates a client associated with the given server port.
- (instancetype)initWithServerPort:(mach_port_t)port;
/// Discards the client's connection and layer.
- (void)invalidate;
/// Identifies the client to the server.
@property (readonly) uint32_t clientId;
/// The root layer supplied to the server.
@property (nullable, strong) CALayer *layer;
@end

NS_ASSUME_NONNULL_END
#endif
