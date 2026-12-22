#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCommissioneeInfo.h>
#import <Matter/MTRDeviceAttestationDelegate.h>
#import <Matter/MTRMetrics.h>
#import <Matter/MTRStructsObjc.h>

@class MTRCommissioningOperation;

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull MTRCommissioningSessionTransportType __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));
extern NSString *const _Nonnull MTRUnpoweredInitialPhase __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));

__attribute__((visibility("default"))) API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), watchos(26.2))
@protocol MTRCommissioningDelegate <NSObject>
@optional
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning readCommissioneeInfo:(nonnull MTRCommissioneeInfo *)info;
@required
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning completedDeviceAttestation:(nonnull MTRDeviceAttestationDeviceInfo *)attestationDeviceInfo error:(nullable NSError *)error completion:(nonnull dispatch_block_t)completion;
@optional
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning needsWiFiCredentialsWithScanResults:(nullable NSArray<MTRNetworkCommissioningClusterWiFiInterfaceScanResultStruct *> *)networks error:(nullable NSError *)error completion:(nonnull void (^)(NSData * _Nonnull __strong, NSData * _Nullable))completion;
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning needsThreadCredentialsWithScanResults:(nullable NSArray<MTRNetworkCommissioningClusterThreadInterfaceScanResultStruct *> *)networks error:(nullable NSError *)error completion:(nonnull void (^)(NSData * _Nonnull))completion;
- (void)commissioningStartingNetworkScan:(nonnull MTRCommissioningOperation *)commissioning;
- (void)commissioningProvisionedNetworkCredentials:(nonnull MTRCommissioningOperation *)commissioning;
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning failedWithError:(nonnull NSError *)error metrics:(nonnull MTRMetrics *)metrics;
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning succeededForNodeID:(nonnull NSNumber *)nodeID metrics:(nonnull MTRMetrics *)metrics;
- (void)commissioning:(nonnull MTRCommissioningOperation *)commissioning succeededForNodeID:(nonnull NSNumber *)nodeID metrics:(nonnull MTRMetrics *)metrics context:(nonnull NSDictionary<NSString *,id> *)context __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0));
@end

#ifdef __cplusplus
}
#endif
