#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRCluster.h>
#import <Matter/MTRDefines.h>
#import <Matter/MTRDeviceController.h>
#import <Matter/MTRDiagnosticLogsType.h>

typedef NSXPCConnection * _Nonnull (^MTRXPCConnectBlock)(void);
typedef void (^MTRDeviceControllerGetterHandler)(id _Nullable __strong, NSError * _Nullable);
typedef void (^MTRValuesHandler)(id _Nullable __strong, NSError * _Nullable);

@interface MTRDeviceController(XPC)
+ (nonnull MTRDeviceController *)sharedControllerWithID:(id<NSCopying> _Nullable)controllerID xpcConnectBlock:(nonnull MTRXPCConnectBlock)xpcConnectBlock __attribute__((visibility("default"))) API_AVAILABLE(ios(16.4), macos(13.3), watchos(9.4), tvos(16.4));
+ (NSArray<NSDictionary<NSString *,id> *> * _Nullable)encodeXPCResponseValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)values;
+ (NSArray<NSDictionary<NSString *,id> *> * _Nullable)decodeXPCResponseValues:(NSArray<NSDictionary<NSString *,id> *> * _Nullable)values;
+ (NSDictionary<NSString *,id> * _Nullable)encodeXPCReadParams:(nonnull MTRReadParams *)params;
+ (MTRReadParams * _Nullable)decodeXPCReadParams:(NSDictionary<NSString *,id> * _Nullable)params;
+ (NSDictionary<NSString *,id> * _Nullable)encodeXPCSubscribeParams:(MTRSubscribeParams * _Nullable)params;
+ (MTRSubscribeParams * _Nullable)decodeXPCSubscribeParams:(NSDictionary<NSString *,id> * _Nullable)params;
+ (nonnull NSXPCInterface *)xpcInterfaceForServerProtocol __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
+ (nonnull NSXPCInterface *)xpcInterfaceForClientProtocol __attribute__((visibility("default"))) API_AVAILABLE(ios(16.5), macos(13.4), watchos(9.5), tvos(16.5));
@end

@protocol MTRDeviceControllerServerProtocol <NSObject>
- (void)getAnyDeviceControllerWithCompletion:(nonnull MTRDeviceControllerGetterHandler)completion;
- (void)readAttributeWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId endpointId:(NSNumber * _Nullable)endpointId clusterId:(NSNumber * _Nullable)clusterId attributeId:(NSNumber * _Nullable)attributeId params:(NSDictionary<NSString *,id> * _Nullable)params completion:(nonnull MTRValuesHandler)completion;
- (void)writeAttributeWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId endpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId attributeId:(nonnull NSNumber *)attributeId value:(nonnull id)value timedWriteTimeout:(NSNumber * _Nullable)timeoutMs completion:(nonnull MTRValuesHandler)completion;
- (void)invokeCommandWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId endpointId:(nonnull NSNumber *)endpointId clusterId:(nonnull NSNumber *)clusterId commandId:(nonnull NSNumber *)commandId fields:(nonnull id)fields timedInvokeTimeout:(NSNumber * _Nullable)timeoutMs completion:(nonnull MTRValuesHandler)completion;
- (void)subscribeAttributeWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId endpointId:(NSNumber * _Nullable)endpointId clusterId:(NSNumber * _Nullable)clusterId attributeId:(NSNumber * _Nullable)attributeId minInterval:(nonnull NSNumber *)minInterval maxInterval:(nonnull NSNumber *)maxInterval params:(NSDictionary<NSString *,id> * _Nullable)params establishedHandler:(nonnull dispatch_block_t)establishedHandler;
- (void)stopReportsWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId completion:(nonnull dispatch_block_t)completion;
- (void)subscribeWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId minInterval:(nonnull NSNumber *)minInterval maxInterval:(nonnull NSNumber *)maxInterval params:(NSDictionary<NSString *,id> * _Nullable)params shouldCache:(BOOL)shouldCache completion:(nonnull MTRStatusCompletion)completion;
- (void)readAttributeCacheWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId endpointId:(NSNumber * _Nullable)endpointId clusterId:(NSNumber * _Nullable)clusterId attributeId:(NSNumber * _Nullable)attributeId completion:(nonnull MTRValuesHandler)completion;
@optional
- (void)getDeviceControllerWithFabricId:(uint64_t)fabricId completion:(nonnull MTRDeviceControllerGetterHandler)completion __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
- (void)downloadLogWithController:(id _Nullable)controller nodeId:(nonnull NSNumber *)nodeId type:(MTRDiagnosticLogType)type timeout:(NSTimeInterval)timeout completion:(nonnull void (^)(NSString * _Nullable __strong, NSError * _Nullable))completion __attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6));
@end

@protocol MTRDeviceControllerClientProtocol <NSObject>
- (void)handleReportWithController:(id _Nullable)controller nodeId:(uint64_t)nodeId values:(id _Nullable)values error:(NSError * _Nullable)error;
@end

@interface MTRDeviceController(Deprecated_XPC)
+ (nonnull MTRDeviceController *)sharedControllerWithId:(id<NSCopying> _Nullable)controllerID xpcConnectBlock:(nonnull MTRXPCConnectBlock)xpcConnectBlock __attribute__((visibility("default"))) __attribute__((swift_attr("@_disfavoredOverload"))) API_DEPRECATED("No longer supported.", ios(16.1, 16.4), macos(13.0, 13.3), watchos(9.1, 9.4), tvos(16.1, 16.4));
@end
