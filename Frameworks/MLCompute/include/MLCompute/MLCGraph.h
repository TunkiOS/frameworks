#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

@class MLCTensor;
@class MLCLayer;
@class MLCTensorData;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCGraph : NSObject
@property (readonly, retain, nonatomic, nullable) MLCDevice *device;
@property (readonly, nonatomic) NSArray<MLCLayer *> * _Nonnull layers;
+ (nonnull instancetype)graph;
@property (readonly, nonatomic) NSString * _Nonnull summarizedDOTDescription;
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer source:(nonnull MLCTensor *)source;
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources;
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources disableUpdate:(BOOL)disableUpdate;
- (MLCTensor * _Nullable)nodeWithLayer:(nonnull MLCLayer *)layer sources:(nonnull NSArray<MLCTensor *> *)sources lossLabels:(nonnull NSArray<MLCTensor *> *)lossLabels;
- (NSArray<MLCTensor *> * _Nullable)splitWithSource:(nonnull MLCTensor *)source splitCount:(NSUInteger)splitCount dimension:(NSUInteger)dimension __attribute__((swift_name("split(source:splitCount:dimension:)")));
- (NSArray<MLCTensor *> * _Nullable)splitWithSource:(nonnull MLCTensor *)source splitSectionLengths:(nonnull NSArray<NSNumber *> *)splitSectionLengths dimension:(NSUInteger)dimension __attribute__((swift_private));
- (MLCTensor * _Nullable)concatenateWithSources:(nonnull NSArray<MLCTensor *> *)sources dimension:(NSUInteger)dimension __attribute__((swift_name("concatenate(sources:dimension:)")));
- (MLCTensor * _Nullable)reshapeWithShape:(nonnull NSArray<NSNumber *> *)shape source:(nonnull MLCTensor *)source __attribute__((swift_private));
- (MLCTensor * _Nullable)transposeWithDimensions:(nonnull NSArray<NSNumber *> *)dimensions source:(nonnull MLCTensor *)source __attribute__((swift_private));
- (MLCTensor * _Nullable)selectWithSources:(nonnull NSArray<MLCTensor *> *)sources condition:(nonnull MLCTensor *)condition API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5)) __attribute__((swift_private));
- (MLCTensor * _Nullable)scatterWithDimension:(NSUInteger)dimension source:(nonnull MLCTensor *)source indices:(nonnull MLCTensor *)indices copyFrom:(nonnull MLCTensor *)copyFrom reductionType:(MLCReductionType)reductionType API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
- (MLCTensor * _Nullable)gatherWithDimension:(NSUInteger)dimension source:(nonnull MLCTensor *)source indices:(nonnull MLCTensor *)indices API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
- (BOOL)bindAndWriteData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData forInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputTensors toDevice:(nonnull MLCDevice *)device batchSize:(NSUInteger)batchSize synchronous:(BOOL)synchronous;
- (BOOL)bindAndWriteData:(nonnull NSDictionary<NSString *,MLCTensorData *> *)inputsData forInputs:(nonnull NSDictionary<NSString *,MLCTensor *> *)inputTensors toDevice:(nonnull MLCDevice *)device synchronous:(BOOL)synchronous;
- (nonnull NSArray<MLCTensor *> *)sourceTensorsForLayer:(nonnull MLCLayer *)layer;
- (nonnull NSArray<MLCTensor *> *)resultTensorsForLayer:(nonnull MLCLayer *)layer;
@end

#ifdef __cplusplus
}
#endif
