#pragma once
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <QuartzCore/CALayer.h>
#import <mach/mach.h>

NS_ASSUME_NONNULL_BEGIN

/// The server that receives layer trees from remote clients.
API_AVAILABLE(macos(10.7), macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST
@interface CARemoteLayerServer : NSObject
/// Returns the shared server.
+ (CARemoteLayerServer *)sharedServer;
/// Returns the port on which the server accepts connections.
@property (readonly) mach_port_t serverPort;
@end
#endif

@interface CALayer (CARemoteLayerServer)
/// Creates a layer representing a remote client's root.
+ (CALayer *)layerWithRemoteClientId:(uint32_t)client_id;
@end

NS_ASSUME_NONNULL_END
