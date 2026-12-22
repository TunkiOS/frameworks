#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphCore.h>
#import <MetalPerformanceShadersGraph/MPSGraphDevice.h>

@protocol MTLTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphTensorData : MPSGraphObject
@property (readonly, copy, nonatomic) MPSShape * _Nonnull shape;
@property (readonly, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic) MPSGraphDevice * _Nonnull device;
- (nonnull instancetype)initWithDevice:(nonnull MPSGraphDevice *)device data:(nonnull NSData *)data shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType;
- (nonnull instancetype)initWithMTLBuffer:(nonnull id<MTLBuffer>)buffer shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType __attribute__((swift_name("init(_:shape:dataType:)")));
- (nonnull instancetype)initWithMTLBuffer:(nonnull id<MTLBuffer>)buffer shape:(nonnull MPSShape *)shape dataType:(MPSDataType)dataType rowBytes:(NSUInteger)rowBytes __attribute__((swift_name("init(_:shape:dataType:rowBytes:)"))) API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4));
- (nonnull instancetype)initWithMPSMatrix:(nonnull MPSMatrix *)matrix __attribute__((swift_name("init(_:)")));
- (nonnull instancetype)initWithMPSMatrix:(nonnull MPSMatrix *)matrix rank:(NSUInteger)rank __attribute__((swift_name("init(_:rank:)")));
- (nonnull instancetype)initWithMPSVector:(nonnull MPSVector *)vector __attribute__((swift_name("init(_:)")));
- (nonnull instancetype)initWithMPSVector:(nonnull MPSVector *)vector rank:(NSUInteger)rank __attribute__((swift_name("init(_:rank:)")));
- (nonnull instancetype)initWithMPSNDArray:(nonnull MPSNDArray *)ndarray __attribute__((swift_name("init(_:)")));
- (nonnull instancetype)initWithMPSImageBatch:(nonnull MPSImageBatch *)imageBatch __attribute__((swift_name("init(_:)")));
- (nonnull instancetype)initWithMTLTensor:(nonnull id<MTLTensor>)tensor __attribute__((swift_name("init(_:)"))) API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0));
- (nonnull MPSNDArray *)mpsndarray;
@end

#ifdef __cplusplus
}
#endif
