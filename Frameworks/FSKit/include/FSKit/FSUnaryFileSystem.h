#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSFileSystemBase.h>
#import <FSKit/FSResource.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSUnaryFileSystem : NSObject <FSFileSystemBase>
@end

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@protocol FSUnaryFileSystemOperations <NSObject>
- (void)probeResource:(nonnull FSResource *)resource replyHandler:(nonnull void (^)(FSProbeResult * _Nullable __strong, NSError * _Nullable))reply API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos) __attribute__((swift_name("probeResource(resource:replyHandler:)")));
- (void)loadResource:(nonnull FSResource *)resource options:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(FSVolume * _Nullable __strong, NSError * _Nullable))reply __attribute__((swift_name("loadResource(resource:options:replyHandler:)"))) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
- (void)unloadResource:(nonnull FSResource *)resource options:(nonnull FSTaskOptions *)options replyHandler:(nonnull void (^)(NSError * _Nullable))reply __attribute__((swift_name("unloadResource(resource:options:replyHandler:)"))) API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@optional
- (void)didFinishLoading API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
