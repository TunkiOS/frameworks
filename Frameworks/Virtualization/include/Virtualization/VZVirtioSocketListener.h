#pragma once
#include <os/availability.h>
#import <Virtualization/VZDefines.h>

@class VZVirtioSocketConnection;
@class VZVirtioSocketDevice;
@protocol VZVirtioSocketListenerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@interface VZVirtioSocketListener : NSObject
@property (weak, nullable) id<VZVirtioSocketListenerDelegate> delegate;
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0))
@protocol VZVirtioSocketListenerDelegate <NSObject>
@optional
- (BOOL)listener:(nonnull VZVirtioSocketListener *)listener shouldAcceptNewConnection:(nonnull VZVirtioSocketConnection *)connection fromSocketDevice:(nonnull VZVirtioSocketDevice *)socketDevice;
@end

#ifdef __cplusplus
}
#endif
