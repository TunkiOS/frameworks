#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>
#import <MLCompute/MLCLayer.h>
#import <MLCompute/MLCLossDescriptor.h>

@class MLCDevice;
@class MLCTensor;

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCLossLayer : MLCLayer
@property (readonly, copy, nonatomic) MLCLossDescriptor * _Nonnull descriptor;
@property (readonly, retain, nonatomic, nullable) MLCTensor *weights;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCLossDescriptor *)lossDescriptor;
+ (nonnull instancetype)layerWithDescriptor:(nonnull MLCLossDescriptor *)lossDescriptor weights:(nonnull MLCTensor *)weights;
+ (nonnull instancetype)softmaxCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weight:(float)weight __attribute__((swift_name("softmaxCrossEntropy(reductionType:labelSmoothing:classCount:weight:)")));
+ (nonnull instancetype)softmaxCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("softmaxCrossEntropy(reductionType:labelSmoothing:classCount:weights:)")));
+ (nonnull instancetype)categoricalCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weight:(float)weight __attribute__((swift_name("categoricalCrossEntropy(reductionType:labelSmoothing:classCount:weight:)")));
+ (nonnull instancetype)categoricalCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing classCount:(NSUInteger)classCount weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("categoricalCrossEntropy(reductionType:labelSmoothing:classCount:weights:)")));
+ (nonnull instancetype)sigmoidCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing weight:(float)weight __attribute__((swift_name("sigmoidCrossEntropy(reductionType:labelSmoothing:weight:)")));
+ (nonnull instancetype)sigmoidCrossEntropyLossWithReductionType:(MLCReductionType)reductionType labelSmoothing:(float)labelSmoothing weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("sigmoidCrossEntropy(reductionType:labelSmoothing:weights:)")));
+ (nonnull instancetype)logLossWithReductionType:(MLCReductionType)reductionType epsilon:(float)epsilon weight:(float)weight __attribute__((swift_name("log(reductionType:epsilon:weight:)")));
+ (nonnull instancetype)logLossWithReductionType:(MLCReductionType)reductionType epsilon:(float)epsilon weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("log(reductionType:epsilon:weights:)")));
+ (nonnull instancetype)huberLossWithReductionType:(MLCReductionType)reductionType delta:(float)delta weight:(float)weight __attribute__((swift_name("huberLoss(reductionType:delta:weight:)")));
+ (nonnull instancetype)huberLossWithReductionType:(MLCReductionType)reductionType delta:(float)delta weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("huberLoss(reductionType:delta:weights:)")));
+ (nonnull instancetype)meanAbsoluteErrorLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight __attribute__((swift_name("meanAbsoluteError(reductionType:weight:)")));
+ (nonnull instancetype)meanAbsoluteErrorLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("meanAbsoluteError(reductionType:weights:)")));
+ (nonnull instancetype)meanSquaredErrorLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight __attribute__((swift_name("meanSquaredError(reductionType:weight:)")));
+ (nonnull instancetype)meanSquaredErrorLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("meanSquaredError(reductionType:weights:)")));
+ (nonnull instancetype)hingeLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight __attribute__((swift_name("hingeLoss(reductionType:weight:)")));
+ (nonnull instancetype)hingeLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("hingeLoss(reductionType:weights:)")));
+ (nonnull instancetype)cosineDistanceLossWithReductionType:(MLCReductionType)reductionType weight:(float)weight __attribute__((swift_name("cosineDistance(reductionType:weight:)")));
+ (nonnull instancetype)cosineDistanceLossWithReductionType:(MLCReductionType)reductionType weights:(MLCTensor * _Nullable)weights __attribute__((swift_name("cosineDistance(reductionType:weights:)")));
@end

#ifdef __cplusplus
}
#endif
