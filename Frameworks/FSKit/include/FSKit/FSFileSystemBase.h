#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>
#import <FSKit/FSContainer.h>
#import <FSKit/FSVolume.h>

@class FSBlockDeviceResource;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSFileSystemBase <NSObject>
@property (copy) FSContainerStatus * _Nonnull containerStatus API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)wipeResource:(nonnull FSBlockDeviceResource *)resource completionHandler:(nonnull void (^)(NSError * _Nullable))completion API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
