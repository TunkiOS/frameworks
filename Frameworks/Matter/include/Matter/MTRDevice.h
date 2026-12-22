#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRAttributeValueWaiter.h>
#import <Matter/MTRBaseClusters.h>
#import <Matter/MTRBaseDevice.h>
#import <Matter/MTRCommandWithRequiredResponse.h>
#import <Matter/MTRDefines.h>

@class MTRDeviceController;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTRDeviceState : NSUInteger;
typedef enum MTRDeviceState MTRDeviceState;

enum MTRDeviceState : NSUInteger {
    MTRDeviceStateUnknown = 0,
    MTRDeviceStateReachable = 1,
    MTRDeviceStateUnreachable = 2
};
@protocol MTRDeviceDelegate;

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRDevice : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull MTRDevice *)deviceWithNodeID:(nonnull NSNumber *)nodeID controller:(nonnull MTRDeviceController *)controller __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@property (readonly, nonatomic) MTRDeviceState state;
@property (readonly) BOOL deviceCachePrimed API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (readonly, nonatomic, nullable) NSDate *estimatedStartTime API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (readonly, nonatomic, nullable) MTRDeviceController *deviceController API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (readonly, copy, nonatomic) NSNumber *nodeID __attribute__((swift_private)) API_AVAILABLE(ios(17.4), macos(14.4), tvos(17.4), watchos(10.4));
@property (readonly, copy, nonatomic, nullable) NSNumber *estimatedSubscriptionLatency API_AVAILABLE(ios(17.6), macos(14.6), tvos(17.6), watchos(10.6));
@property (readonly, copy, nonatomic, nullable) NSNumber *vendorID API_AVAILABLE(ios(18.3), macos(15.3), tvos(18.3), watchos(11.3));
@property (readonly, copy, nonatomic, nullable) NSNumber *productID API_AVAILABLE(ios(18.3), macos(15.3), tvos(18.3), watchos(11.3));
@property (readonly, nonatomic) MTRNetworkCommissioningFeature networkCommissioningFeatures API_AVAILABLE(ios(18.4), macos(15.4), tvos(18.4), watchos(11.4));
- (void)setDelegate:(nonnull id<MTRDeviceDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 18.0), macos(13.0, 15.0), watchos(9.1, 11.0), tvos(16.1, 18.0));
- (void)addDelegate:(nonnull id<MTRDeviceDelegate>)delegate queue:(nonnull dispatch_queue_t)queue __attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0), tvos(18.0));
- (void)addDelegate:(nonnull id<MTRDeviceDelegate>)delegate queue:(nonnull dispatch_queue_t)queue interestedPathsForAttributes:(NSArray * _Nullable)interestedPathsForAttributes interestedPathsForEvents:(NSArray * _Nullable)interestedPathsForEvents __attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0), tvos(18.0));
- (void)removeDelegate:(nonnull id<MTRDeviceDelegate>)delegate __attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), macos(15.0), watchos(11.0), tvos(18.0));
- (NSDictionary<NSString *,id> * _Nullable)readAttributeWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID params:(MTRReadParams * _Nullable)params;
- (void)writeAttributeWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID value:(nonnull id)value expectedValueInterval:(nonnull NSNumber *)expectedValueInterval timedWriteTimeout:(NSNumber * _Nullable)timeout;
- (nonnull NSArray<NSDictionary<NSString *,id> *> *)readAttributePaths:(nonnull NSArray<MTRAttributeRequestPath *> *)attributePaths __attribute__((visibility("default"))) API_AVAILABLE(ios(18.2), macos(15.2), watchos(11.2), tvos(18.2));
- (nonnull NSDictionary<MTRAttributePath *,NSDictionary<NSString *,id> *> *)descriptorClusters __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (void)invokeCommandWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID commandFields:(NSDictionary<NSString *,id> * _Nullable)commandFields expectedValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)expectedValues expectedValueInterval:(NSNumber * _Nullable)expectedValueInterval queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.4), macos(14.4), watchos(10.4), tvos(17.4));
- (void)invokeCommandWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID commandFields:(nonnull id)commandFields expectedValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)expectedValues expectedValueInterval:(NSNumber * _Nullable)expectedValueInterval timedInvokeTimeout:(NSNumber * _Nullable)timeout queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)invokeCommands:(nonnull NSArray<NSArray<MTRCommandWithRequiredResponse *> *> *)commands queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(18.4), macos(15.4), watchos(11.4), tvos(18.4));
- (void)openCommissioningWindowWithSetupPasscode:(nonnull NSNumber *)setupPasscode discriminator:(nonnull NSNumber *)discriminator duration:(nonnull NSNumber *)duration queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceOpenCommissioningWindowHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
- (void)openCommissioningWindowWithDiscriminator:(nonnull NSNumber *)discriminator duration:(nonnull NSNumber *)duration queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceOpenCommissioningWindowHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (void)downloadLogOfType:(MTRDiagnosticLogType)type timeout:(NSTimeInterval)timeout queue:(nonnull dispatch_queue_t)queue completion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (nonnull MTRAttributeValueWaiter *)waitForAttributeValues:(nonnull NSDictionary<MTRAttributePath *,NSDictionary<NSString *,id> *> *)values timeout:(NSTimeInterval)timeout queue:(nonnull dispatch_queue_t)queue completion:(nonnull void (^)(NSError * _Nullable))completion __attribute__((visibility("default"))) API_AVAILABLE(ios(18.3), macos(15.3), watchos(11.3), tvos(18.3));
@end

extern NSString *const _Nonnull MTRPreviousDataKey __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
extern NSString *const _Nonnull MTRDataVersionKey __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));

@protocol MTRDeviceDelegate <NSObject>
- (void)device:(nonnull MTRDevice *)device stateChanged:(MTRDeviceState)state;
- (void)device:(nonnull MTRDevice *)device receivedAttributeReport:(nonnull NSArray<NSDictionary<NSString *,id> *> *)attributeReport;
- (void)device:(nonnull MTRDevice *)device receivedEventReport:(nonnull NSArray<NSDictionary<NSString *,id> *> *)eventReport;
@optional
- (void)deviceBecameActive:(nonnull MTRDevice *)device __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)deviceCachePrimed:(nonnull MTRDevice *)device __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
- (void)deviceConfigurationChanged:(nonnull MTRDevice *)device __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@end

@interface MTRDevice(Deprecated)
+ (nonnull MTRDevice *)deviceWithNodeID:(uint64_t)nodeID deviceController:(nonnull MTRDeviceController *)deviceController __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)invokeCommandWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID commandFields:(nonnull id)commandFields expectedValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)expectedValues expectedValueInterval:(NSNumber * _Nullable)expectedValueInterval timedInvokeTimeout:(NSNumber * _Nullable)timeout clientQueue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

#ifdef __cplusplus
}
#endif
