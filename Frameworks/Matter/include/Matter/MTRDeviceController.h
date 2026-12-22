#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCommissionableBrowserDelegate.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTROperationalCertificateIssuer.h>

@class MTRBaseDevice;
@class MTRDevice;
@class MTRServerEndpoint;
@class MTRDeviceControllerAbstractParameters;
typedef void (^MTRDeviceConnectionCallback)(MTRBaseDevice * _Nullable __strong, NSError * _Nullable) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@class MTRCommissioningParameters;
@class MTRCommissionableBrowserResult;
@class MTRSetupPayload;
@protocol MTRDevicePairingDelegate;
@protocol MTRDeviceControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDeviceController : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nullable MTRDeviceController *)initWithParameters:(nonnull MTRDeviceControllerAbstractParameters *)parameters error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (readonly, getter=isSuspended, nonatomic) BOOL suspended API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2));
@property (readonly, nonatomic) NSUUID * _Nonnull uniqueIdentifier API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (readonly, nonatomic, nullable) NSNumber *controllerNodeID API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
@property (readonly, nonatomic) NSArray<MTRDevice *> * _Nonnull devices API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (BOOL)setupCommissioningSessionWithPayload:(nonnull MTRSetupPayload *)payload newNodeID:(nonnull NSNumber *)newNodeID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
- (BOOL)setupCommissioningSessionWithDiscoveredDevice:(nonnull MTRCommissionableBrowserResult *)discoveredDevice payload:(nonnull MTRSetupPayload *)payload newNodeID:(nonnull NSNumber *)newNodeID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (BOOL)commissionNodeWithID:(nonnull NSNumber *)nodeID commissioningParams:(nonnull MTRCommissioningParameters *)commissioningParams error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (BOOL)continueCommissioningDevice:(nonnull void *)opaqueDeviceHandle ignoreAttestationFailure:(BOOL)ignoreAttestationFailure error:(NSError * _Nullable * _Nullable)error;
- (BOOL)cancelCommissioningForNodeID:(nonnull NSNumber *)nodeID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (nullable MTRBaseDevice *)deviceBeingCommissionedWithNodeID:(nonnull NSNumber *)nodeID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)preWarmCommissioningSession __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.4, 17.6), macos(13.3, 14.6), watchos(9.4, 10.6), tvos(16.4, 17.6));
- (void)setDeviceControllerDelegate:(nonnull id<MTRDeviceControllerDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)addDeviceControllerDelegate:(nonnull id<MTRDeviceControllerDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
- (void)removeDeviceControllerDelegate:(nonnull id<MTRDeviceControllerDelegate>)delegate __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
- (BOOL)startBrowseForCommissionables:(nonnull id<MTRCommissionableBrowserDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (BOOL)stopBrowseForCommissionables __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (NSData * _Nullable)attestationChallengeForDeviceID:(nonnull NSNumber *)deviceID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (BOOL)addServerEndpoint:(nonnull MTRServerEndpoint *)endpoint __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)removeServerEndpoint:(nonnull MTRServerEndpoint *)endpoint queue:(nonnull dispatch_queue_t)queue completion:(nonnull dispatch_block_t)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)removeServerEndpoint:(nonnull MTRServerEndpoint *)endpoint __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)forgetDeviceWithNodeID:(nonnull NSNumber *)nodeID __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
+ (nullable NSData *)computePASEVerifierForSetupPasscode:(nonnull NSNumber *)setupPasscode iterations:(nonnull NSNumber *)iterations salt:(nonnull NSData *)salt error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)suspend __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
- (void)resume __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
@property (readonly, nonatomic) NSArray<NSNumber *> * _Nonnull nodesWithStoredData API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (void)shutdown;
@end

@interface MTRDeviceController(Deprecated)
@property (readonly, nonatomic, nullable) NSNumber *controllerNodeId API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), tvos(16.1, 16.4), watchos(9.1, 9.4));
- (nullable NSData *)fetchAttestationChallengeForDeviceId:(uint64_t)deviceId __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)getBaseDevice:(uint64_t)deviceID queue:(nonnull dispatch_queue_t)queue completionHandler:(nonnull MTRDeviceConnectionCallback)completionHandler __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)pairDevice:(uint64_t)deviceID discriminator:(uint16_t)discriminator setupPINCode:(uint32_t)setupPINCode error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)pairDevice:(uint64_t)deviceID address:(nonnull NSString *)address port:(uint16_t)port setupPINCode:(uint32_t)setupPINCode error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)pairDevice:(uint64_t)deviceID onboardingPayload:(nonnull NSString *)onboardingPayload error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)commissionDevice:(uint64_t)deviceId commissioningParams:(nonnull MTRCommissioningParameters *)commissioningParams error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)stopDevicePairing:(uint64_t)deviceID error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (nullable MTRBaseDevice *)getDeviceBeingCommissioned:(uint64_t)deviceId error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (BOOL)openPairingWindow:(uint64_t)deviceID duration:(NSUInteger)duration error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (nullable NSString *)openPairingWindowWithPIN:(uint64_t)deviceID duration:(NSUInteger)duration discriminator:(NSUInteger)discriminator setupPIN:(NSUInteger)setupPIN error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (nullable NSData *)computePaseVerifier:(uint32_t)setupPincode iterations:(uint32_t)iterations salt:(nonnull NSData *)salt __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)setPairingDelegate:(nonnull id<MTRDevicePairingDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)setNocChainIssuer:(nonnull id<MTRNOCChainIssuer>)nocChainIssuer queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
