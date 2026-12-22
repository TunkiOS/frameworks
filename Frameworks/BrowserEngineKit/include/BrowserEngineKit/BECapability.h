#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <BrowserEngineKit/BEMacros.h>
#import <BrowserEngineKit/BEWebContentProcess.h>
#import <BrowserEngineKit/BERenderingProcess.h>
#import <BrowserEngineKit/BENetworkingProcess.h>

@class AVCaptureSession;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.3)) API_UNAVAILABLE(tvos, watchos, visionos)
@protocol BEProcessCapabilityGrant <NSObject>
- (BOOL)invalidate;
@property (readonly, getter=isValid) BOOL valid;
@end

__attribute__((swift_private)) API_AVAILABLE(ios(17.4)) API_UNAVAILABLE(macos, watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEMediaEnvironment : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithWebPageURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
- (BOOL)activateWithError:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(17.4, 27.0));
- (BOOL)suspendWithError:(NSError * _Nullable * _Nullable)error API_DEPRECATED("No longer supported.", ios(17.4, 27.0));
- (nullable AVCaptureSession *)makeCaptureSessionWithError:(NSError * _Nullable * _Nullable)error;
@end

__attribute__((swift_private)) API_AVAILABLE(macos(14.3), ios(17.4)) API_UNAVAILABLE(watchos, tvos, visionos) __attribute__((visibility("default")))
@interface BEProcessCapability : NSObject
+ (nonnull instancetype)mediaPlaybackAndCaptureWithEnvironment:(nonnull BEMediaEnvironment *)environment API_UNAVAILABLE(macos);
+ (nonnull instancetype)screenCaptureWithEnvironment:(nonnull BEMediaEnvironment *)environment API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos);
+ (nonnull instancetype)background;
+ (nonnull instancetype)foreground;
+ (nonnull instancetype)suspended;
- (nonnull id<BEProcessCapabilityGrant>)requestWithError:(NSError * _Nullable * _Nullable)error;
- (BOOL)activateWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos);
- (BOOL)suspendWithError:(NSError * _Nullable * _Nullable)error API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(macos);
@end

API_AVAILABLE(ios(17.4), macos(14.3)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface BEWebContentProcess(Capability)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(ios(17.6)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface BEWebContentProcess(CapabilityInvalidationHandler)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error invalidationHandler:(nonnull void (^)(void))invalidationHandler;
@end

API_AVAILABLE(ios(17.4), macos(14.3)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface BERenderingProcess(Capability)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(ios(17.6)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface BERenderingProcess(CapabilityInvalidationHandler)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error invalidationHandler:(nonnull void (^)(void))invalidationHandler;
@end

API_AVAILABLE(ios(17.4), macos(14.3)) API_UNAVAILABLE(tvos, watchos, visionos)
@interface BENetworkingProcess(Capability)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error;
@end

API_AVAILABLE(ios(17.6)) API_UNAVAILABLE(macos, tvos, watchos, visionos)
@interface BENetworkingProcess(CapabilityInvalidationHandler)
- (nullable id<BEProcessCapabilityGrant>)grantCapability:(nonnull BEProcessCapability *)capability error:(NSError * _Nullable * _Nullable)error invalidationHandler:(nonnull void (^)(void))invalidationHandler;
@end

#ifdef __cplusplus
}
#endif
