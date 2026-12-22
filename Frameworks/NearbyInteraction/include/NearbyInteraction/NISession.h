#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <NearbyInteraction/NIAlgorithmConvergenceStatusReason.h>
#import <NearbyInteraction/NIConfiguration.h>
#import <NearbyInteraction/NIDeviceCapability.h>
#import <NearbyInteraction/NIExport.h>
#import <NearbyInteraction/NINearbyObject.h>
#import <NearbyInteraction/NIDLTDOAMeasurement.h>
#import <simd/simd.h>

@class NINearbyObject;
@class ARSession;
@protocol NISessionDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default"))) extern simd_float4x4 NINearbyObjectWorldTransformNotAvailable NS_SWIFT_UNAVAILABLE("Not available in Swift.");

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NISession : NSObject
@property (readonly, getter=isSupported, nonatomic, class) BOOL supported API_DEPRECATED("No longer supported.", ios(14.0, 16.0), watchos(7.3, 9.0)) API_UNAVAILABLE(macos, tvos);
@property (readonly, nonatomic, class) id<NIDeviceCapability> _Nonnull deviceCapabilities API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);
@property (nonatomic, weak, nullable) id<NISessionDelegate> delegate;
@property (nonatomic, strong, nullable) dispatch_queue_t delegateQueue;
@property (readonly, copy, nonatomic, nullable) NIDiscoveryToken *discoveryToken;
@property (readonly, copy, nonatomic, nullable) NIConfiguration *configuration;
- (void)runWithConfiguration:(nonnull NIConfiguration *)configuration __attribute__((swift_name("run(_:)")));
- (void)pause;
- (void)invalidate;
- (void)setARSession:(nonnull ARSession *)session __attribute__((swift_name("setARSession(_:)"))) API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos);
- (void)updateMotionState:(NIMotionActivityState)motionState forObjectWithToken:(nonnull NIDiscoveryToken *)token __attribute__((swift_name("updateMotionState(_:forObjectWithToken:)"))) API_AVAILABLE(ios(27.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos);
- (simd_float4x4)worldTransformForObject:(nonnull NINearbyObject *)object API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(watchos) __attribute__((swift_private));
@end

enum __attribute__((enum_extensibility(open))) NINearbyObjectRemovalReason : NSInteger;
typedef enum NINearbyObjectRemovalReason NINearbyObjectRemovalReason API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos);

enum __attribute__((swift_name("NINearbyObject.RemovalReason"))) NINearbyObjectRemovalReason : NSInteger {
    NINearbyObjectRemovalReasonTimeout,
    NINearbyObjectRemovalReasonPeerEnded
};
enum __attribute__((enum_extensibility(open))) NIAlgorithmConvergenceStatus : NSInteger;
typedef enum NIAlgorithmConvergenceStatus NIAlgorithmConvergenceStatus API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos);

enum __attribute__((swift_private)) NIAlgorithmConvergenceStatus : NSInteger {
    NIAlgorithmConvergenceStatusUnknown,
    NIAlgorithmConvergenceStatusNotConverged,
    NIAlgorithmConvergenceStatusConverged
};

API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos) __attribute__((visibility("default")))
@interface NIAlgorithmConvergence : NSObject <NSCopying, NSSecureCoding>
@property (readonly, nonatomic) NIAlgorithmConvergenceStatus status __attribute__((swift_private));
@property (readonly, nonatomic) NSArray<NIAlgorithmConvergenceStatusReason> *reasons NS_SWIFT_UNAVAILABLE("Not available in Swift.");
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(ios(14.0), watchos(7.3)) API_UNAVAILABLE(macos, tvos)
@protocol NISessionDelegate <NSObject>
@optional
- (void)session:(nonnull NISession *)session didUpdateNearbyObjects:(nonnull NSArray<__kindof NINearbyObject *> *)nearbyObjects __attribute__((swift_name("session(_:didUpdate:)")));
- (void)session:(nonnull NISession *)session didRemoveNearbyObjects:(nonnull NSArray<__kindof NINearbyObject *> *)nearbyObjects withReason:(NINearbyObjectRemovalReason)reason __attribute__((swift_name("session(_:didRemove:reason:)")));
- (void)sessionWasSuspended:(nonnull NISession *)session;
- (void)sessionSuspensionEnded:(nonnull NISession *)session;
- (void)session:(nonnull NISession *)session didInvalidateWithError:(nonnull NSError *)error __attribute__((swift_name("session(_:didInvalidateWith:)")));
- (void)session:(nonnull NISession *)session didGenerateShareableConfigurationData:(nonnull NSData *)shareableConfigurationData forObject:(nonnull NINearbyObject *)object API_AVAILABLE(ios(15.0), watchos(8.0)) API_UNAVAILABLE(tvos, macos);
- (void)session:(nonnull NISession *)session didUpdateAlgorithmConvergence:(nonnull NIAlgorithmConvergence *)convergence forObject:(NINearbyObject * _Nullable)object API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(tvos, macos) __attribute__((swift_name("session(_:didUpdateAlgorithmConvergence:for:)")));
- (void)session:(nonnull NISession *)session didUpdateDLTDOAMeasurements:(nonnull NSArray<__kindof NIDLTDOAMeasurement *> *)measurements __attribute__((swift_name("session(_:didUpdateDLTDOA:)"))) API_AVAILABLE(ios(26.0)) API_UNAVAILABLE(watchos, tvos, macos, visionos, macCatalyst);
- (void)sessionDidStartRunning:(nonnull NISession *)session API_AVAILABLE(ios(16.0), watchos(9.0)) API_UNAVAILABLE(tvos, macos);
@end

#ifdef __cplusplus
}
#endif
