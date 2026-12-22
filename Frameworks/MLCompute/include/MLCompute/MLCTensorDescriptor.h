#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCTensorDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MLCDataType dataType;
@property (readonly, nonatomic) NSUInteger dimensionCount;
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *shape __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *stride __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger tensorAllocationSizeInBytes;
@property (readonly, copy, nonatomic, nullable) NSArray<NSNumber *> *sequenceLengths __attribute__((swift_private));
@property (readonly, nonatomic) BOOL sortedSequences;
@property (readonly, copy, nonatomic, nullable) NSArray<NSNumber *> *batchSizePerSequenceStep __attribute__((swift_private));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, class) NSUInteger maxTensorDimensions;
+ (instancetype _Nullable)descriptorWithShape:(nonnull NSArray<NSNumber *> *)shape dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (instancetype _Nullable)descriptorWithShape:(nonnull NSArray<NSNumber *> *)shape sequenceLengths:(nonnull NSArray<NSNumber *> *)sequenceLengths sortedSequences:(BOOL)sortedSequences dataType:(MLCDataType)dataType __attribute__((swift_private));
+ (instancetype _Nullable)descriptorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannels batchSize:(NSUInteger)batchSize;
+ (instancetype _Nullable)descriptorWithWidth:(NSUInteger)width height:(NSUInteger)height featureChannelCount:(NSUInteger)featureChannelCount batchSize:(NSUInteger)batchSize dataType:(MLCDataType)dataType;
+ (instancetype _Nullable)convolutionWeightsDescriptorWithWidth:(NSUInteger)width height:(NSUInteger)height inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount dataType:(MLCDataType)dataType __attribute__((swift_name("init(convolutionWeightsWithWidth:height:inputFeatureChannelCount:outputFeatureChannelCount:dataType:)")));
+ (instancetype _Nullable)convolutionWeightsDescriptorWithInputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount dataType:(MLCDataType)dataType __attribute__((swift_name("init(convolutionWeightsWithInputFeatureChannelCount:outputFeatureChannelCount:dataType:)")));
+ (instancetype _Nullable)convolutionBiasesDescriptorWithFeatureChannelCount:(NSUInteger)featureChannelCount dataType:(MLCDataType)dataType __attribute__((swift_name("init(convolutionBiasesWithFeatureChannelCount:dataType:)")));
@end

#ifdef __cplusplus
}
#endif
