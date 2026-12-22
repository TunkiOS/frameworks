#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCDevice;
@class MLCTensorDescriptor;
@class MLCTensorData;
@class MLCTensorOptimizerDeviceData;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCTensor : NSObject <NSCopying>
@property (readonly, nonatomic) NSUInteger tensorID;
@property (readonly, copy, nonatomic) MLCTensorDescriptor * _Nonnull descriptor;
@property (readonly, retain, nonatomic, nullable) NSData *data;
@property (readwrite, copy, nonatomic) NSString * _Nonnull label;
@property (readonly, retain, nonatomic, nullable) MLCDevice *device;
@property (readonly, copy, nonatomic) NSArray<MLCTensorData *> * _Nonnull optimizerData;
@property (readonly, copy, nonatomic) NSArray<MLCTensorOptimizerDeviceData *> * _Nonnull optimizerDeviceData;
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor;
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor randomInitializerType:(MLCRandomInitializerType)randomInitializerType;
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor fillWithData:(nonnull NSNumber *)fillData;
+ (nonnull instancetype)tensorWithDescriptor:(nonnull MLCTensorDescriptor *)tensorDescriptor data:(nonnull MLCTensorData *)data;
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape __attribute__((swift_private));
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape randomInitializerType:(MLCRandomInitializerType)randomInitializerType __attribute__((swift_private));
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape randomInitializerType:(MLCRandomInitializerType)randomInitializerType dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape data:(nonnull MLCTensorData *)data dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (nonnull instancetype)tensorWithShape:(nonnull NSArray<NSNumber *> *)shape fillWithData:(nonnull NSNumber *)fillData dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize;
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize fillWithData:(float)fillData dataType:(MLCDataType)dataType;
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType;
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(nonnull MLCTensorData *)data;
+ (nonnull instancetype)tensorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(nonnull MLCTensorData *)data dataType:(MLCDataType)dataType;
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize;
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType;
+ (nonnull instancetype)tensorWithSequenceLength:(NSUInteger)sequenceLength featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(MLCTensorData * _Nullable)data;
+ (instancetype _Nullable)tensorWithSequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize randomInitializerType:(MLCRandomInitializerType)randomInitializerType __attribute__((swift_private));
+ (instancetype _Nullable)tensorWithSequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize data:(MLCTensorData * _Nullable)data __attribute__((swift_private));
@property (readonly, nonatomic) BOOL hasValidNumerics;
- (BOOL)synchronizeData;
- (BOOL)synchronizeOptimizerData;
- (BOOL)copyDataFromDeviceMemoryToBytes:(nonnull void *)bytes length:(NSUInteger)length synchronizeWithDevice:(BOOL)synchronizeWithDevice;
- (BOOL)bindAndWriteData:(nonnull MLCTensorData *)data toDevice:(nonnull MLCDevice *)device;
- (BOOL)bindOptimizerData:(nonnull NSArray<MLCTensorData *> *)data deviceData:(NSArray<MLCTensorOptimizerDeviceData *> * _Nullable)deviceData;
- (MLCTensor * _Nullable)tensorByQuantizingToType:(MLCDataType)type scale:(float)scale bias:(NSInteger)bias __attribute__((swift_name("quantized(to:scale:bias:)"))) API_AVAILABLE(macos(12.0), ios(15), tvos(15));
- (MLCTensor * _Nullable)tensorByQuantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias axis:(NSInteger)axis __attribute__((swift_name("quantized(to:scale:bias:axis:)"))) API_AVAILABLE(macos(12.0), ios(15), tvos(15));
- (MLCTensor * _Nullable)tensorByDequantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias __attribute__((swift_name("dequantized(to:scale:zeroPoint:)"))) API_AVAILABLE(macos(12.0), ios(15), tvos(15));
- (MLCTensor * _Nullable)tensorByDequantizingToType:(MLCDataType)type scale:(nonnull MLCTensor *)scale bias:(nonnull MLCTensor *)bias axis:(NSInteger)axis __attribute__((swift_name("dequantized(to:scale:bias:axis:)"))) API_AVAILABLE(macos(12.0), ios(15), tvos(15));
@end

#ifdef __cplusplus
}
#endif
