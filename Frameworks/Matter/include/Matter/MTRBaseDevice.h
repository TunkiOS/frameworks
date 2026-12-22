#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCluster.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDiagnosticLogsType.h>

@class MTRSetupPayload;
@class MTRDeviceController;
typedef void (^MTRDeviceResponseHandler)(NSArray<NSDictionary<NSString *,id> *> * _Nullable __strong, NSError * _Nullable);
typedef void (^MTRDeviceReportHandler)(NSArray * _Nonnull);
typedef void (^MTRDeviceErrorHandler)(NSError * _Nonnull);
typedef void (^MTRDeviceResubscriptionScheduledHandler)(NSError * _Nonnull __strong, NSNumber * _Nonnull);
typedef void (^MTRDeviceOpenCommissioningWindowHandler)(MTRSetupPayload * _Nullable __strong, NSError * _Nullable) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const _Nonnull MTRAttributePathKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRCommandPathKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTREventPathKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRDataKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRErrorKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRTypeKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRValueKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRContextTagKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRSignedIntegerValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRUnsignedIntegerValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRBooleanValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRUTF8StringValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTROctetStringValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRFloatValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRDoubleValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRNullValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRStructureValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTRArrayValueType __attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1));
extern NSString *const _Nonnull MTREventNumberKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
extern NSString *const _Nonnull MTREventPriorityKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
extern NSString *const _Nonnull MTREventTimeTypeKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
extern NSString *const _Nonnull MTREventSystemUpTimeKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
extern NSString *const _Nonnull MTREventTimestampDateKey __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
extern NSString *const _Nonnull MTREventIsHistoricalKey __attribute__((visibility("default"))) API_AVAILABLE(ios(17.3), macos(14.3), watchos(10.3), tvos(17.3));
@class MTRClusterStateCacheContainer;
@class MTRAttributeCacheContainer;
@class MTRReadParams;
@class MTRSubscribeParams;
enum __attribute__((enum_extensibility(open))) MTRTransportType : uint8_t;
typedef enum MTRTransportType MTRTransportType;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4)) MTRTransportType : uint8_t {
    MTRTransportTypeUndefined = 0,
    MTRTransportTypeUDP,
    MTRTransportTypeBLE,
    MTRTransportTypeTCP,
    MTRTransportTypeWiFiPAF __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0)),
    MTRTransportTypeNFC __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0)),
    MTRTransportTypeThreadMeshcop __attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), watchos(27.0), tvos(27.0)),
    MTRTransportTypeProxy __attribute__((visibility("default"))) API_AVAILABLE(ios(27.2), macos(27.2), watchos(27.2), tvos(27.2))
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTRAttributeRequestPath : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic, nullable) NSNumber *endpoint API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, copy, nonatomic, nullable) NSNumber *cluster API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, copy, nonatomic, nullable) NSNumber *attribute API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
+ (nonnull MTRAttributeRequestPath *)requestPathWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID attributeID:(NSNumber * _Nullable)attributeID __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0))
@interface MTREventRequestPath : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic, nullable) NSNumber *endpoint API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, copy, nonatomic, nullable) NSNumber *cluster API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
@property (readonly, copy, nonatomic, nullable) NSNumber *event API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0), watchos(10.0));
+ (nonnull MTREventRequestPath *)requestPathWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID eventID:(NSNumber * _Nullable)eventID __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRBaseDevice : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull MTRBaseDevice *)deviceWithNodeID:(nonnull NSNumber *)nodeID controller:(nonnull MTRDeviceController *)controller __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@property (readonly) MTRTransportType sessionTransportType API_AVAILABLE(ios(16.4), macos(13.3), tvos(16.4), watchos(9.4));
- (void)subscribeWithQueue:(nonnull dispatch_queue_t)queue params:(nonnull MTRSubscribeParams *)params clusterStateCacheContainer:(MTRClusterStateCacheContainer * _Nullable)clusterStateCacheContainer attributeReportHandler:(MTRDeviceReportHandler _Nullable)attributeReportHandler eventReportHandler:(MTRDeviceReportHandler _Nullable)eventReportHandler errorHandler:(nonnull MTRDeviceErrorHandler)errorHandler subscriptionEstablished:(MTRSubscriptionEstablishedHandler _Nullable)subscriptionEstablished resubscriptionScheduled:(MTRDeviceResubscriptionScheduledHandler _Nullable)resubscriptionScheduled __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)readAttributesWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID attributeID:(NSNumber * _Nullable)attributeID params:(MTRReadParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)readAttributePaths:(NSArray<MTRAttributeRequestPath *> * _Nullable)attributePaths eventPaths:(NSArray<MTREventRequestPath *> * _Nullable)eventPaths params:(MTRReadParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (void)writeAttributeWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID value:(nonnull id)value timedWriteTimeout:(NSNumber * _Nullable)timeoutMs queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)invokeCommandWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID commandFields:(nonnull id)commandFields timedInvokeTimeout:(NSNumber * _Nullable)timeoutMs queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)subscribeToAttributesWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID attributeID:(NSNumber * _Nullable)attributeID params:(MTRSubscribeParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue reportHandler:(nonnull MTRDeviceResponseHandler)reportHandler subscriptionEstablished:(MTRSubscriptionEstablishedHandler _Nullable)subscriptionEstablished __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)subscribeToAttributePaths:(NSArray<MTRAttributeRequestPath *> * _Nullable)attributePaths eventPaths:(NSArray<MTREventRequestPath *> * _Nullable)eventPaths params:(MTRSubscribeParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue reportHandler:(nonnull MTRDeviceResponseHandler)reportHandler subscriptionEstablished:(MTRSubscriptionEstablishedHandler _Nullable)subscriptionEstablished resubscriptionScheduled:(MTRDeviceResubscriptionScheduledHandler _Nullable)resubscriptionScheduled __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (void)deregisterReportHandlersWithQueue:(nonnull dispatch_queue_t)queue completion:(nonnull dispatch_block_t)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)openCommissioningWindowWithSetupPasscode:(nonnull NSNumber *)setupPasscode discriminator:(nonnull NSNumber *)discriminator duration:(nonnull NSNumber *)duration queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceOpenCommissioningWindowHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.2), macos(13.1), watchos(9.2), tvos(16.2));
- (void)openCommissioningWindowWithDiscriminator:(nonnull NSNumber *)discriminator duration:(nonnull NSNumber *)duration queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceOpenCommissioningWindowHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
- (void)readEventsWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID eventID:(NSNumber * _Nullable)eventID params:(MTRReadParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)subscribeToEventsWithEndpointID:(NSNumber * _Nullable)endpointID clusterID:(NSNumber * _Nullable)clusterID eventID:(NSNumber * _Nullable)eventID params:(MTRSubscribeParams * _Nullable)params queue:(nonnull dispatch_queue_t)queue reportHandler:(nonnull MTRDeviceResponseHandler)reportHandler subscriptionEstablished:(MTRSubscriptionEstablishedHandler _Nullable)subscriptionEstablished __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
- (void)downloadLogOfType:(MTRDiagnosticLogType)type timeout:(NSTimeInterval)timeout queue:(nonnull dispatch_queue_t)queue completion:(nonnull void (^)(NSURL * _Nullable __strong, NSError * _Nullable))completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4))
@interface MTRClusterPath : NSObject <NSCopying, NSSecureCoding>
@property (readonly, copy, nonatomic) NSNumber * _Nonnull endpoint;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull cluster;
+ (nonnull MTRClusterPath *)clusterPathWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAttributePath : MTRClusterPath <NSSecureCoding>
@property (readonly, copy, nonatomic) NSNumber * _Nonnull attribute;
+ (nonnull MTRAttributePath *)attributePathWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID attributeID:(nonnull NSNumber *)attributeID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTREventPath : MTRClusterPath
@property (readonly, copy, nonatomic) NSNumber * _Nonnull event;
+ (nonnull MTREventPath *)eventPathWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID eventID:(nonnull NSNumber *)eventID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRCommandPath : MTRClusterPath
@property (readonly, copy, nonatomic) NSNumber * _Nonnull command;
+ (nonnull MTRCommandPath *)commandPathWithEndpointID:(nonnull NSNumber *)endpointID clusterID:(nonnull NSNumber *)clusterID commandID:(nonnull NSNumber *)commandID __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
@end

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTRAttributeReport : NSObject
@property (readonly, copy, nonatomic) MTRAttributePath * _Nonnull path;
@property (readonly, copy, nonatomic, nullable) id value;
@property (readonly, copy, nonatomic, nullable) NSError *error;
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

enum __attribute__((enum_extensibility(open))) MTREventTimeType : NSUInteger;
typedef enum MTREventTimeType MTREventTimeType;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5)) MTREventTimeType : NSUInteger {
    MTREventTimeTypeSystemUpTime = 0,
    MTREventTimeTypeTimestampDate
};
enum __attribute__((enum_extensibility(open))) MTREventPriority : NSUInteger;
typedef enum MTREventPriority MTREventPriority;

enum __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5)) MTREventPriority : NSUInteger {
    MTREventPriorityDebug = 0,
    MTREventPriorityInfo = 1,
    MTREventPriorityCritical = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(16.1), macos(13.0), watchos(9.1), tvos(16.1))
@interface MTREventReport : NSObject
@property (readonly, copy, nonatomic) MTREventPath * _Nonnull path;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull eventNumber;
@property (readonly, copy, nonatomic) NSNumber * _Nonnull priority;
@property (readonly, nonatomic) MTREventTimeType eventTimeType API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (readonly, nonatomic) NSTimeInterval systemUpTime API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (readonly, copy, nonatomic, nullable) NSDate *timestampDate API_AVAILABLE(ios(16.5), macos(13.4), tvos(16.5), watchos(9.5));
@property (readonly, copy, nonatomic, nullable) id value;
@property (readonly, copy, nonatomic, nullable) NSError *error;
- (nullable instancetype)initWithResponseValue:(nonnull NSDictionary<NSString *,id> *)responseValue error:(NSError * _Nullable * _Nullable)error __attribute__((visibility("default"))) API_AVAILABLE(ios(17.0), macos(14.0), watchos(10.0), tvos(17.0));
@end

@interface MTRBaseDevice(Deprecated)
- (void)subscribeWithQueue:(nonnull dispatch_queue_t)queue minInterval:(uint16_t)minInterval maxInterval:(uint16_t)maxInterval params:(MTRSubscribeParams * _Nullable)params cacheContainer:(MTRAttributeCacheContainer * _Nullable)attributeCacheContainer attributeReportHandler:(MTRDeviceReportHandler _Nullable)attributeReportHandler eventReportHandler:(MTRDeviceReportHandler _Nullable)eventReportHandler errorHandler:(nonnull MTRDeviceErrorHandler)errorHandler subscriptionEstablished:(dispatch_block_t _Nullable)subscriptionEstablishedHandler resubscriptionScheduled:(MTRDeviceResubscriptionScheduledHandler _Nullable)resubscriptionScheduledHandler __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)readAttributeWithEndpointId:(NSNumber * _Nullable)endpointId clusterId:(NSNumber * _Nullable)clusterId attributeId:(NSNumber * _Nullable)attributeId params:(MTRReadParams * _Nullable)params clientQueue:(nonnull dispatch_queue_t)clientQueue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)writeAttributeWithEndpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId attributeId:(nonnull NSNumber *)attributeId value:(nonnull id)value timedWriteTimeout:(NSNumber * _Nullable)timeoutMs clientQueue:(nonnull dispatch_queue_t)clientQueue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)invokeCommandWithEndpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId commandId:(nonnull NSNumber *)commandId commandFields:(nonnull id)commandFields timedInvokeTimeout:(NSNumber * _Nullable)timeoutMs clientQueue:(nonnull dispatch_queue_t)clientQueue completion:(nonnull MTRDeviceResponseHandler)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)subscribeAttributeWithEndpointId:(NSNumber * _Nullable)endpointId clusterId:(NSNumber * _Nullable)clusterId attributeId:(NSNumber * _Nullable)attributeId minInterval:(nonnull NSNumber *)minInterval maxInterval:(nonnull NSNumber *)maxInterval params:(MTRSubscribeParams * _Nullable)params clientQueue:(nonnull dispatch_queue_t)clientQueue reportHandler:(nonnull MTRDeviceResponseHandler)reportHandler subscriptionEstablished:(dispatch_block_t _Nullable)subscriptionEstablishedHandler __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)deregisterReportHandlersWithClientQueue:(nonnull dispatch_queue_t)queue completion:(nonnull dispatch_block_t)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

@interface MTRAttributePath(Deprecated)
+ (nonnull instancetype)attributePathWithEndpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId attributeId:(nonnull NSNumber *)attributeId __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

@interface MTREventPath(Deprecated)
+ (nonnull instancetype)eventPathWithEndpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId eventId:(nonnull NSNumber *)eventId __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

@interface MTRCommandPath(Deprecated)
+ (nonnull instancetype)commandPathWithEndpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId commandId:(nonnull NSNumber *)commandId __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end

@interface MTREventReport(Deprecated)
@property (readonly, copy, nonatomic) NSNumber * _Nonnull timestamp API_DEPRECATED("No longer supported.", ios(16.1, 16.5), macos(13.0, 13.4), tvos(16.1, 16.5), watchos(9.1, 9.5));
@end

#ifdef __cplusplus
}
#endif
