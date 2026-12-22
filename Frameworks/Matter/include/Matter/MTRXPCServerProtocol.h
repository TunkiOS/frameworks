#pragma once
#include <os/availability.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull MTRDeviceControllerRegistrationNodeIDsKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationNodeIDKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationControllerContextKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationControllerNodeIDKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationControllerIsRunningKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationDeviceInternalStateKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationControllerCompressedFabricIDKey __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathsForAttributesKey __attribute__((visibility("default")));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathsForEventsKey __attribute__((visibility("default")));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathEndpointIDKey __attribute__((visibility("default")));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathClusterIDKey __attribute__((visibility("default")));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathAttributeIDKey __attribute__((visibility("default")));
extern NSString *const _Nonnull MTRDeviceControllerRegistrationInterestedPathEventIDKey __attribute__((visibility("default")));

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), tvos(18.2), watchos(11.2))
@protocol MTRXPCServerProtocol_MTRDevice <NSObject>
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID getStateWithReply:(nonnull void (^)(MTRDeviceState))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID getDeviceCachePrimedWithReply:(nonnull void (^)(BOOL))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID getEstimatedStartTimeWithReply:(nonnull void (^)(NSDate * _Nullable))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID getEstimatedSubscriptionLatencyWithReply:(nonnull void (^)(NSNumber * _Nullable))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID readAttributeWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID params:(MTRReadParams * _Nullable)params withReply:(nonnull void (^)(NSDictionary<NSString *,id> * _Nullable))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID writeAttributeWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID value:(nonnull id)value expectedValueInterval:(NSNumber * _Nullable)expectedValueInterval timedWriteTimeout:(NSNumber * _Nullable)timeout;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID readAttributePaths:(nonnull NSArray<MTRAttributeRequestPath *> *)attributePaths withReply:(nonnull void (^)(NSArray<NSDictionary<NSString *,id> *> * _Nonnull))reply;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID invokeCommandWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID commandFields:(nonnull id)commandFields expectedValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)expectedValues expectedValueInterval:(NSNumber * _Nullable)expectedValueInterval timedInvokeTimeout:(NSNumber * _Nullable)timeout serverSideProcessingTimeout:(NSNumber * _Nullable)serverSideProcessingTimeout completion:(nonnull MTRDeviceResponseHandler)completion;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID openCommissioningWindowWithSetupPasscode:(nonnull NSNumber *)setupPasscode discriminator:(nonnull NSNumber *)discriminator duration:(nonnull NSNumber *)duration completion:(nonnull MTRDeviceOpenCommissioningWindowHandler)completion;
- (oneway void)downloadLogOfType:(MTRDiagnosticLogType)type nodeID:(nonnull NSNumber *)nodeID timeout:(NSTimeInterval)timeout completion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion;
@optional
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID downloadLogOfType:(MTRDiagnosticLogType)type timeout:(NSTimeInterval)timeout completion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion;
- (oneway void)deviceController:(nonnull NSUUID *)controller nodeID:(nonnull NSNumber *)nodeID invokeCommands:(nonnull NSArray<NSArray<MTRCommandWithRequiredResponse *> *> *)commands completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), tvos(18.3), watchos(11.3))
@protocol MTRXPCServerProtocol_MTRDeviceController <NSObject>
@optional
- (oneway void)deviceController:(nonnull NSUUID *)controller deleteNodeID:(nonnull NSNumber *)nodeID __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (oneway void)deviceController:(nonnull NSUUID *)controller registerNodeID:(nonnull NSNumber *)nodeID;
- (oneway void)deviceController:(nonnull NSUUID *)controller unregisterNodeID:(nonnull NSNumber *)nodeID;
- (oneway void)deviceController:(nonnull NSUUID *)controller updateControllerConfiguration:(nonnull NSDictionary *)controllerState __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
- (oneway void)deviceController:(nonnull NSUUID *)controller getNodesWithStoredDataWithReply:(nonnull void (^)(NSArray<NSNumber *> * _Nonnull))reply __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), tvos(18.3), watchos(11.3))
@protocol MTRXPCServerProtocol <NSObject, MTRXPCServerProtocol_MTRDevice, MTRXPCServerProtocol_MTRDeviceController>
@optional
- (oneway void)deviceController:(nonnull NSUUID *)controller checkInWithContext:(nonnull NSDictionary *)context;
@end

#ifdef __cplusplus
}
#endif
