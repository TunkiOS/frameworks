#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>
#import <MPSNeuralNetwork/MPSCNNTypes.h>
#import <MPSCore/MPSState.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLossDataDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MPSDataLayout layout;
@property (readonly, nonatomic) MTLSize size;
@property (readwrite, nonatomic) NSUInteger bytesPerRow;
@property (readwrite, nonatomic) NSUInteger bytesPerImage;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nullable MPSCNNLossDataDescriptor *)cnnLossDataDescriptorWithData:(NSData * _Nonnull)data layout:(MPSDataLayout)layout size:(MTLSize)size;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLossLabels : MPSState
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device labelsDescriptor:(MPSCNNLossDataDescriptor * _Nonnull)labelsDescriptor;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossImageSize:(MTLSize)lossImageSize labelsDescriptor:(MPSCNNLossDataDescriptor * _Nonnull)labelsDescriptor weightsDescriptor:(MPSCNNLossDataDescriptor * _Nullable)weightsDescriptor __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossImageSize:(MTLSize)lossImageSize labelsImage:(MPSImage * _Nonnull)labelsImage weightsImage:(MPSImage * _Nullable)weightsImage API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0)) __attribute__((objc_designated_initializer));
- (nonnull MPSImage *)lossImage;
- (nonnull MPSImage *)labelsImage;
- (nonnull MPSImage *)weightsImage;
@end

typedef NSArray<MPSCNNLossLabels *> MPSCNNLossLabelsBatch API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLossDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MPSCNNLossType lossType;
@property (readwrite, nonatomic) MPSCNNReductionType reductionType;
@property (readwrite, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readwrite, nonatomic) float weight;
@property (readwrite, nonatomic) float labelSmoothing;
@property (readwrite, nonatomic) NSUInteger numberOfClasses;
@property (readwrite, nonatomic) float epsilon;
@property (readwrite, nonatomic) float delta;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull MPSCNNLossDescriptor *)cnnLossDescriptorWithType:(MPSCNNLossType)lossType reductionType:(MPSCNNReductionType)reductionType;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLoss : MPSCNNKernel
@property (readonly, nonatomic) MPSCNNLossType lossType;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) float weight;
@property (readonly, nonatomic) float labelSmoothing;
@property (readonly, nonatomic) NSUInteger numberOfClasses;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) float delta;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImage:labels:destinationImage:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels __attribute__((swift_name("encode(commandBuffer:sourceImage:labels:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels destinationImages:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImages:labels:destinationImages:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels __attribute__((swift_name("encode(commandBuffer:sourceImages:labels:)")));
@end

API_AVAILABLE(macos(10.14), ios(12), macCatalyst(13.0), tvos(12))
@interface MPSCNNYOLOLossDescriptor : NSObject <NSCopying>
@property (readwrite, retain, nonatomic, nonnull) MPSCNNLossDescriptor *XYLossDescriptor;
@property (readwrite, retain, nonatomic, nonnull) MPSCNNLossDescriptor *WHLossDescriptor;
@property (readwrite, retain, nonatomic, nonnull) MPSCNNLossDescriptor *confidenceLossDescriptor;
@property (readwrite, retain, nonatomic, nonnull) MPSCNNLossDescriptor *classesLossDescriptor;
@property (readwrite, nonatomic) MPSCNNReductionType reductionType;
@property (readwrite, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readwrite, nonatomic) BOOL rescore;
@property (readwrite, nonatomic) float scaleXY;
@property (readwrite, nonatomic) float scaleWH;
@property (readwrite, nonatomic) float scaleNoObject;
@property (readwrite, nonatomic) float scaleObject;
@property (readwrite, nonatomic) float scaleClass;
@property (readwrite, nonatomic) float minIOUForObjectPresence;
@property (readwrite, nonatomic) float maxIOUForObjectAbsence;
@property (readwrite, nonatomic) NSUInteger numberOfAnchorBoxes;
@property (readwrite, retain, nonatomic, nonnull) NSData *anchorBoxes;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull MPSCNNYOLOLossDescriptor *)cnnLossDescriptorWithXYLossType:(MPSCNNLossType)XYLossType WHLossType:(MPSCNNLossType)WHLossType confidenceLossType:(MPSCNNLossType)confidenceLossType classesLossType:(MPSCNNLossType)classesLossType reductionType:(MPSCNNReductionType)reductionType anchorBoxes:(NSData * _Nonnull)anchorBoxes numberOfAnchorBoxes:(NSUInteger)numberOfAnchorBoxes;
@end

API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0))
@interface MPSCNNYOLOLoss : MPSCNNKernel
@property (readonly, retain, nonatomic, nonnull) MPSCNNLoss *lossXY;
@property (readonly, retain, nonatomic, nonnull) MPSCNNLoss *lossWH;
@property (readonly, retain, nonatomic, nonnull) MPSCNNLoss *lossConfidence;
@property (readonly, retain, nonatomic, nonnull) MPSCNNLoss *lossClasses;
@property (readonly, nonatomic) float scaleXY;
@property (readonly, nonatomic) float scaleWH;
@property (readonly, nonatomic) float scaleNoObject;
@property (readonly, nonatomic) float scaleObject;
@property (readonly, nonatomic) float scaleClass;
@property (readonly, nonatomic) float minIOUForObjectPresence;
@property (readonly, nonatomic) float maxIOUForObjectAbsence;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) NSUInteger numberOfAnchorBoxes;
@property (readonly, retain, nonatomic, nonnull) NSData *anchorBoxes;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)lossDescriptor __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels destinationImage:(MPSImage * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImage:labels:destinationImage:)")));
- (MPSImage * _Nonnull)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImage:(MPSImage * _Nonnull)sourceImage labels:(MPSCNNLossLabels * _Nonnull)labels __attribute__((swift_name("encode(commandBuffer:sourceImage:labels:)")));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels destinationImages:(MPSImageBatch * _Nonnull)destinationImage __attribute__((swift_name("encode(commandBuffer:sourceImages:labels:destinationImages:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImage labels:(MPSCNNLossLabelsBatch * _Nonnull)labels __attribute__((swift_name("encode(commandBuffer:sourceImages:labels:)")));
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNForwardLoss : MPSCNNKernel
@property (readonly, nonatomic) MPSCNNLossType lossType;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) NSUInteger numberOfClasses;
@property (readwrite, nonatomic) float weight;
@property (readwrite, nonatomic) float labelSmoothing;
@property (readwrite, nonatomic) float epsilon;
@property (readwrite, nonatomic) float delta;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (void)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights destinationStates:(MPSStateBatch * _Nullable)destinationStates destinationImages:(MPSImageBatch * _Nonnull)destinationImages __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:labels:weights:destinationStates:destinationImages:)")));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights destinationStates:(MPSStateBatch * _Nullable * _Nullable)outStates destinationStateIsTemporary:(BOOL)isTemporary __attribute__((swift_name("encodeBatch(commandBuffer:sourceImages:labels:weights:outStates:isTemporary:)")));
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNLossGradient : MPSCNNBinaryKernel
@property (readonly, nonatomic) MPSCNNLossType lossType;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) NSUInteger numberOfClasses;
@property (readwrite, nonatomic) float weight;
@property (readwrite, nonatomic) float labelSmoothing;
@property (readwrite, nonatomic) float epsilon;
@property (readwrite, nonatomic) float delta;
@property (readwrite, nonatomic) BOOL computeLabelGradients;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)lossDescriptor __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (MPSImageBatch * _Nonnull)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights sourceStates:(MPSStateBatch * _Nullable)sourceStates __attribute__((swift_name("encodeBatch(commandBuffer:sourceGradients:sourceImages:labels:weights:sourceStates:)")));
- (void)encodeBatchToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer sourceGradients:(MPSImageBatch * _Nonnull)sourceGradients sourceImages:(MPSImageBatch * _Nonnull)sourceImages labels:(MPSImageBatch * _Nonnull)labels weights:(MPSImageBatch * _Nullable)weights sourceStates:(MPSStateBatch * _Nullable)sourceStates destinationGradients:(MPSImageBatch * _Nonnull)destinationGradients __attribute__((swift_name("encodeBatch(commandBuffer:sourceGradients:sourceImages:labels:weights:sourceStates:destinationGradients:)")));
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNInitialGradient : MPSCNNKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
@end

#ifdef __cplusplus
}
#endif
