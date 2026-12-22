#pragma once
#include <os/availability.h>
#import <MPSCore/MPSImage.h>
#import <MPSCore/MPSState.h>
#import <MPSNeuralNetwork/MPSNeuralNetworkTypes.h>
#import <MPSNeuralNetwork/MPSCNNNeuronType.h>
#import <MPSNeuralNetwork/MPSCNNMath.h>
#import <MPSNeuralNetwork/MPSCNNTypes.h>

@protocol MPSHandle <NSSecureCoding, NSObject>
- (NSString * _Nullable)label;
@end

@protocol MPSNNTrainableNode <NSObject>
@property (readwrite, nonatomic) MPSNNTrainingStyle trainingStyle;
@end

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNImageNode : NSObject
- (nonnull instancetype)initWithHandle:(NSObject<MPSHandle> * _Nullable)handle __attribute__((objc_designated_initializer));
+ (nonnull instancetype)nodeWithHandle:(NSObject<MPSHandle> * _Nullable)handle;
+ (nonnull instancetype)exportedNodeWithHandle:(NSObject<MPSHandle> * _Nullable)handle;
- (nonnull instancetype)init __attribute__((unavailable));
@property (readwrite, retain, nonatomic, nullable) id<MPSHandle> handle;
@property (readwrite, nonatomic) MPSImageFeatureChannelFormat format;
@property (readwrite, retain, nonatomic, nonnull) id<MPSImageAllocator> imageAllocator;
@property (readwrite, nonatomic) BOOL exportFromGraph;
@property (readwrite, nonatomic) BOOL synchronizeResource API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@property (readwrite, nonatomic) BOOL stopGradient API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNStateNode : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (retain, nonatomic, nullable) id<MPSHandle> handle;
@property (readwrite, nonatomic) BOOL exportFromGraph;
@property (readwrite, nonatomic) BOOL synchronizeResource API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNGradientStateNode : MPSNNStateNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNConvolutionGradientStateNode : MPSNNGradientStateNode
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNConvolutionTransposeGradientStateNode : MPSCNNConvolutionGradientStateNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNBinaryGradientStateNode : MPSNNStateNode
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNMultiaryGradientStateNode : MPSNNStateNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNArithmeticGradientStateNode : MPSNNBinaryGradientStateNode
@end

@class MPSNNFilterNode;
@class MPSNNGradientFilterNode;
typedef void (^MPSGradientNodeBlock)(MPSNNFilterNode * _Nonnull __strong, MPSNNFilterNode * _Nonnull __strong, MPSNNImageNode * _Nonnull __strong, MPSNNImageNode * _Nonnull);

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNFilterNode : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, nonnull) MPSNNImageNode *resultImage;
@property (readonly, nonatomic, nullable) MPSNNStateNode *resultState;
@property (readonly, nonatomic, nullable) NSArray<MPSNNStateNode *> *resultStates;
@property (readwrite, retain, nonatomic, nonnull) id<MPSNNPadding> paddingPolicy;
@property (copy, atomic, nullable) NSString *label;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSource:(MPSNNImageNode * _Nonnull)gradientImage;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages;
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages;
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSource:(MPSNNImageNode * _Nonnull)gradientImage;
- (NSArray<MPSNNFilterNode *> * _Nullable)trainingGraphWithSourceGradient:(MPSNNImageNode * _Nullable)gradientImage nodeHandler:(MPSGradientNodeBlock _Nullable)nodeHandler API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNGradientFilterNode : MPSNNFilterNode
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient __attribute__((unavailable));
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient __attribute__((unavailable));
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSource:(MPSNNImageNode * _Nonnull)sourceGradient __attribute__((unavailable));
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSource:(MPSNNImageNode * _Nonnull)sourceGradient __attribute__((unavailable));
@end

@class MPSCNNConvolutionDescriptor;
@protocol MPSCNNConvolutionDataSource;

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNConvolutionNode : MPSNNFilterNode <MPSNNTrainableNode>
@property (readwrite, nonatomic) MPSNNTrainingStyle trainingStyle API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
@property (readwrite, nonatomic) MPSNNConvolutionAccumulatorPrecisionOption accumulatorPrecision API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights;
@property (readonly, nonatomic, nullable) MPSCNNConvolutionGradientStateNode *convolutionGradientState API_AVAILABLE(ios(11.3), macCatalyst(13.0), macos(10.13.4), tvos(11.3));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNFullyConnectedNode : MPSCNNConvolutionNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNBinaryConvolutionNode : MPSCNNConvolutionNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@property (readonly, nonatomic, nullable) MPSCNNConvolutionGradientStateNode *convolutionGradientState __attribute__((unavailable)) API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNBinaryFullyConnectedNode : MPSCNNBinaryConvolutionNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights scaleValue:(float)scaleValue type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode weights:(nonnull id<MPSCNNConvolutionDataSource>)weights outputBiasTerms:(const float * _Nullable)outputBiasTerms outputScaleTerms:(const float * _Nullable)outputScaleTerms inputBiasTerms:(const float * _Nullable)inputBiasTerms inputScaleTerms:(const float * _Nullable)inputScaleTerms type:(MPSCNNBinaryConvolutionType)type flags:(MPSCNNBinaryConvolutionFlags)flags API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNConvolutionTransposeNode : MPSCNNConvolutionNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nullable)convolutionGradientState weights:(nonnull id<MPSCNNConvolutionDataSource>)weights API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nullable)convolutionGradientState weights:(nonnull id<MPSCNNConvolutionDataSource>)weights API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@property (readonly, nonatomic, nullable) MPSCNNConvolutionGradientStateNode *convolutionGradientState __attribute__((unavailable)) API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(10.13), tvos(11.0));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNConvolutionGradientNode : MPSNNGradientFilterNode <MPSNNTrainableNode>
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNFullyConnectedGradientNode : MPSCNNConvolutionGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionGradientState:(MPSCNNConvolutionGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNConvolutionTransposeGradientNode : MPSCNNConvolutionGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionTransposeGradientState:(MPSCNNConvolutionTransposeGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage convolutionTransposeGradientState:(MPSCNNConvolutionTransposeGradientStateNode * _Nonnull)gradientState weights:(nullable id<MPSCNNConvolutionDataSource>)weights;
@end

@class MPSNNNeuronDescriptor;

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor API_AVAILABLE(macos(10.14), ios(12.0), macCatalyst(13.0), tvos(12.0));
@property (readonly, nonatomic) float a;
@property (readonly, nonatomic) float b;
@property (readonly, nonatomic) float c;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronAbsoluteNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronELUNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronReLUNNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronLinearNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronReLUNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronSigmoidNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronHardSigmoidNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronSoftPlusNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronSoftSignNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronTanHNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNeuronPReLUNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode aData:(NSData * _Nonnull)aData;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode aData:(NSData * _Nonnull)aData;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((unavailable));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronPowerNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronExponentialNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronLogarithmNode : MPSCNNNeuronNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode a:(float)a b:(float)b c:(float)c;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNNeuronGeLUNode : MPSCNNNeuronNode
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNNeuronGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState descriptor:(MPSNNNeuronDescriptor * _Nonnull)descriptor;
@property (readonly, nonatomic) MPSNNNeuronDescriptor * _Nonnull descriptor;
- (nonnull instancetype)init __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNUnaryReductionNode : MPSNNFilterNode
@property (readwrite, nonatomic) MTLRegion clipRectSource;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionRowMinNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionColumnMinNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsMinNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsArgumentMinNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionRowMaxNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionColumnMaxNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsMaxNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsArgumentMaxNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionRowMeanNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionColumnMeanNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsMeanNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionSpatialMeanNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionRowSumNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionColumnSumNode : MPSNNUnaryReductionNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionFeatureChannelsSumNode : MPSNNUnaryReductionNode
@property (readwrite, nonatomic) float weight;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNPoolingNode : MPSNNFilterNode
@property (readonly, nonatomic) NSUInteger kernelWidth API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic) NSUInteger kernelHeight API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic) NSUInteger strideInPixelsX API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
@property (readonly, nonatomic) NSUInteger strideInPixelsY API_AVAILABLE(ios(12.0), macCatalyst(13.0), macos(10.14), tvos(12.0));
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNPoolingAverageNode : MPSCNNPoolingNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNPoolingL2NormNode : MPSCNNPoolingNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNPoolingMaxNode : MPSCNNPoolingNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNDilatedPoolingMaxNode : MPSNNFilterNode
@property (readonly, nonatomic) NSUInteger dilationRateX;
@property (readonly, nonatomic) NSUInteger dilationRateY;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride dilationRate:(NSUInteger)dilationRate;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size stride:(NSUInteger)stride dilationRate:(NSUInteger)dilationRate;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode filterSize:(NSUInteger)size;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNPoolingGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY paddingPolicy:(nullable id<MPSNNPadding>)paddingPolicy;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY paddingPolicy:(nullable id<MPSNNPadding>)paddingPolicy;
@property (readonly, nonatomic) NSUInteger kernelWidth;
@property (readonly, nonatomic) NSUInteger kernelHeight;
@property (readonly, nonatomic) NSUInteger strideInPixelsX;
@property (readonly, nonatomic) NSUInteger strideInPixelsY;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNPoolingMaxGradientNode : MPSCNNPoolingGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNPoolingAverageGradientNode : MPSCNNPoolingGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNPoolingL2NormGradientNode : MPSCNNPoolingGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDilatedPoolingMaxGradientNode : MPSCNNPoolingGradientNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInPixelsX:(NSUInteger)strideInPixelsX strideInPixelsY:(NSUInteger)strideInPixelsY dilationRateX:(NSUInteger)dilationRateX dilationRateY:(NSUInteger)dilationRateY;
@property (readonly, nonatomic) NSUInteger dilationRateX;
@property (readonly, nonatomic) NSUInteger dilationRateY;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNNormalizationNode : MPSNNFilterNode
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNSpatialNormalizationNode : MPSCNNNormalizationNode
@property (readwrite, nonatomic) NSUInteger kernelWidth;
@property (readwrite, nonatomic) NSUInteger kernelHeight;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNSpatialNormalizationGradientNode : MPSNNGradientFilterNode
@property (readwrite, nonatomic) NSUInteger kernelWidth;
@property (readwrite, nonatomic) NSUInteger kernelHeight;
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize;
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNLocalContrastNormalizationNode : MPSCNNNormalizationNode
@property (readwrite, nonatomic) float pm;
@property (readwrite, nonatomic) float ps;
@property (readwrite, nonatomic) float p0;
@property (readwrite, nonatomic) NSUInteger kernelWidth;
@property (readwrite, nonatomic) NSUInteger kernelHeight;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLocalContrastNormalizationGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight;
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@property (readwrite, nonatomic) float p0;
@property (readwrite, nonatomic) float pm;
@property (readwrite, nonatomic) float ps;
@property (readonly, nonatomic) NSUInteger kernelWidth;
@property (readonly, nonatomic) NSUInteger kernelHeight;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNCrossChannelNormalizationNode : MPSCNNNormalizationNode
@property (readwrite, nonatomic) NSUInteger kernelSizeInFeatureChannels;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode kernelSize:(NSUInteger)kernelSize __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNCrossChannelNormalizationGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState kernelSize:(NSUInteger)kernelSize;
@property (readonly, nonatomic) NSUInteger kernelSize;
@end

@protocol MPSCNNInstanceNormalizationDataSource;

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNInstanceNormalizationNode : MPSNNFilterNode <MPSNNTrainableNode>
@property (readwrite, nonatomic) MPSNNTrainingStyle trainingStyle API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNInstanceNormalizationDataSource>)dataSource;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNInstanceNormalizationGradientNode : MPSNNGradientFilterNode <MPSNNTrainableNode>
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

@protocol MPSCNNGroupNormalizationDataSource;

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNGroupNormalizationNode : MPSNNFilterNode <MPSNNTrainableNode>
@property (readwrite, nonatomic) MPSNNTrainingStyle trainingStyle API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNGroupNormalizationDataSource>)dataSource;
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSCNNGroupNormalizationGradientNode : MPSNNGradientFilterNode <MPSNNTrainableNode>
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

@protocol MPSCNNBatchNormalizationDataSource;

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationNode : MPSNNFilterNode <MPSNNTrainableNode>
@property (readwrite, nonatomic) MPSCNNBatchNormalizationFlags flags;
@property (readwrite, nonatomic) MPSNNTrainingStyle trainingStyle API_AVAILABLE(ios(13.0), macCatalyst(13.0), macos(10.15), tvos(13.0));
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source dataSource:(nonnull id<MPSCNNBatchNormalizationDataSource>)dataSource;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNBatchNormalizationGradientNode : MPSNNGradientFilterNode <MPSNNTrainableNode>
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

@protocol MPSImageTransformProvider <NSSecureCoding, NSObject>
- (MPSScaleTransform)transformForSourceImage:(MPSImage * _Nonnull)image handle:(id<MPSHandle> _Nullable)handle;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNScaleNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode outputSize:(MTLSize)size;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode transformProvider:(id<MPSImageTransformProvider> _Nullable)transformProvider outputSize:(MTLSize)size;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode outputSize:(MTLSize)size;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode transformProvider:(id<MPSImageTransformProvider> _Nullable)transformProvider outputSize:(MTLSize)size;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNBilinearScaleNode : MPSNNScaleNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNLanczosScaleNode : MPSNNScaleNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNBinaryArithmeticNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes;
+ (nonnull instancetype)nodeWithLeftSource:(MPSNNImageNode * _Nonnull)left rightSource:(MPSNNImageNode * _Nonnull)right;
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes;
- (nonnull instancetype)initWithLeftSource:(MPSNNImageNode * _Nonnull)left rightSource:(MPSNNImageNode * _Nonnull)right;
- (nonnull Class)gradientClass;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
- (NSArray<MPSNNGradientFilterNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3));
@property (readwrite, nonatomic) float primaryScale;
@property (readwrite, nonatomic) float secondaryScale;
@property (readwrite, nonatomic) float bias;
@property (readwrite, nonatomic) NSUInteger primaryStrideInPixelsX;
@property (readwrite, nonatomic) NSUInteger primaryStrideInPixelsY;
@property (readwrite, nonatomic) NSUInteger primaryStrideInFeatureChannels;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsX;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsY;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInFeatureChannels;
@property (readwrite, nonatomic) float minimumValue;
@property (readwrite, nonatomic) float maximumValue;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNAdditionNode : MPSNNBinaryArithmeticNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNSubtractionNode : MPSNNBinaryArithmeticNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNMultiplicationNode : MPSNNBinaryArithmeticNode
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNDivisionNode : MPSNNBinaryArithmeticNode
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNComparisonNode : MPSNNBinaryArithmeticNode
@property (readwrite, nonatomic) MPSNNComparisonType comparisonType;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNArithmeticGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNBinaryGradientStateNode * _Nonnull)gradientState isSecondarySourceFilter:(BOOL)isSecondarySourceFilter;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNBinaryGradientStateNode * _Nonnull)gradientState isSecondarySourceFilter:(BOOL)isSecondarySourceFilter;
- (nonnull instancetype)initWithGradientImages:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages forwardFilter:(MPSNNFilterNode * _Nonnull)filter isSecondarySourceFilter:(BOOL)isSecondarySourceFilter;
@property (readwrite, nonatomic) float primaryScale;
@property (readwrite, nonatomic) float secondaryScale;
@property (readwrite, nonatomic) float bias;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsX;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInPixelsY;
@property (readwrite, nonatomic) NSUInteger secondaryStrideInFeatureChannels;
@property (readwrite, nonatomic) float minimumValue;
@property (readwrite, nonatomic) float maximumValue;
@property (readonly, nonatomic) BOOL isSecondarySourceFilter;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNAdditionGradientNode : MPSNNArithmeticGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNSubtractionGradientNode : MPSNNArithmeticGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNMultiplicationGradientNode : MPSNNArithmeticGradientNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDropoutNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels __attribute__((objc_designated_initializer));
@property (readonly, nonatomic) float keepProbability;
@property (readonly, nonatomic) NSUInteger seed;
@property (readonly, nonatomic) MTLSize maskStrideInPixels;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNDropoutGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState keepProbability:(float)keepProbability seed:(NSUInteger)seed maskStrideInPixels:(MTLSize)maskStrideInPixels;
@property (readonly, nonatomic) float keepProbability;
@property (readonly, nonatomic) NSUInteger seed;
@property (readonly, nonatomic) MTLSize maskStrideInPixels;
@end

@class MPSCNNLossDescriptor;

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNLabelsNode : MPSNNStateNode
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLossNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
@property (readonly, retain, nonatomic, nonnull) MPSNNLabelsNode *inputLabels;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
@end

@class MPSCNNYOLOLossDescriptor;

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNYOLOLossNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source lossDescriptor:(MPSCNNYOLOLossDescriptor * _Nonnull)descriptor;
@property (readonly, retain, nonatomic, nonnull) MPSNNLabelsNode *inputLabels;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSNNConcatenationNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes;
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSNNConcatenationGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)gradientSourceNode sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)gradientSourceNode sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReshapeNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source resultWidth:(NSUInteger)resultWidth resultHeight:(NSUInteger)resultHeight resultFeatureChannels:(NSUInteger)resultFeatureChannels;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source resultWidth:(NSUInteger)resultWidth resultHeight:(NSUInteger)resultHeight resultFeatureChannels:(NSUInteger)resultFeatureChannels;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReshapeGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNReductionSpatialMeanGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNPadNode : MPSNNFilterNode
@property (readwrite, nonatomic) float fillValue;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter edgeMode:(MPSImageEdgeMode)edgeMode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source paddingSizeBefore:(MPSImageCoordinate)paddingSizeBefore paddingSizeAfter:(MPSImageCoordinate)paddingSizeAfter edgeMode:(MPSImageEdgeMode)edgeMode;
@end

API_AVAILABLE(macos(10.14.1), ios(12.1), macCatalyst(13.0), tvos(12.1))
@interface MPSNNPadGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNSoftMaxNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNSoftMaxGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNLogSoftMaxNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLogSoftMaxGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNUpsamplingNearestNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY;
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSCNNUpsamplingBilinearNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode integerScaleFactorX:(NSUInteger)integerScaleFactorX integerScaleFactorY:(NSUInteger)integerScaleFactorY alignCorners:(BOOL)alignCorners;
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
@property (readonly, nonatomic) BOOL alignCorners;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNUpsamplingNearestGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY;
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNUpsamplingBilinearGradientNode : MPSNNGradientFilterNode
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState scaleFactorX:(double)scaleFactorX scaleFactorY:(double)scaleFactorY;
@property (readonly, nonatomic) double scaleFactorX;
@property (readonly, nonatomic) double scaleFactorY;
@end

@protocol MPSNNGramMatrixCallback <NSObject, NSSecureCoding, NSCopying>
- (float)alphaForSourceImage:(MPSImage * _Nonnull)sourceImage destinationImage:(MPSImage * _Nonnull)destinationImage;
@end

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNGramMatrixCalculationNode : MPSNNFilterNode
@property (readonly, nonatomic) float alpha;
@property (readwrite, retain, nonatomic, nullable) id<MPSNNGramMatrixCallback> propertyCallBack;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)sourceNode alpha:(float)alpha;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)sourceNode alpha:(float)alpha;
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNGramMatrixCalculationGradientNode : MPSNNGradientFilterNode
@property (readonly, nonatomic) float alpha;
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState;
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState alpha:(float)alpha;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage gradientState:(MPSNNGradientStateNode * _Nonnull)gradientState alpha:(float)alpha;
@end

@protocol MPSNNLossCallback <NSObject, NSSecureCoding, NSCopying>
- (float)scalarWeightForSourceImage:(MPSImage * _Nonnull)sourceImage destinationImage:(MPSImage * _Nonnull)destinationImage;
@end

@class MPSNNLossGradientNode;

API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNForwardLossNode : MPSNNFilterNode
@property (readonly, nonatomic) MPSCNNLossType lossType;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) NSUInteger numberOfClasses;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) float weight;
@property (readonly, nonatomic) float labelSmoothing;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) float delta;
@property (readwrite, retain, nonatomic, nullable) id<MPSNNLossCallback> propertyCallBack;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nonnull)weights lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nullable)weights lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source labels:(MPSNNImageNode * _Nonnull)labels lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor;
- (MPSNNLossGradientNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient;
- (NSArray<MPSNNLossGradientNode *> * _Nonnull)gradientFiltersWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceGradient;
- (MPSNNLossGradientNode * _Nonnull)gradientFilterWithSource:(MPSNNImageNode * _Nonnull)sourceGradient;
- (NSArray<MPSNNLossGradientNode *> * _Nonnull)gradientFiltersWithSource:(MPSNNImageNode * _Nonnull)sourceGradient;
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNLossGradientNode : MPSNNGradientFilterNode
@property (readonly, nonatomic) MPSCNNLossType lossType;
@property (readonly, nonatomic) MPSCNNReductionType reductionType;
@property (readonly, nonatomic) NSUInteger numberOfClasses;
@property (readonly, nonatomic) BOOL reduceAcrossBatch API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), tvos(14.0));
@property (readonly, nonatomic) float weight;
@property (readonly, nonatomic) float labelSmoothing;
@property (readonly, nonatomic) float epsilon;
@property (readonly, nonatomic) float delta;
@property (readonly, nonatomic) BOOL isLabelsGradientFilter;
@property (readwrite, retain, nonatomic, nullable) id<MPSNNLossCallback> propertyCallBack;
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nonnull)weights gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
+ (nonnull instancetype)nodeWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
+ (nonnull instancetype)nodeWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels weights:(MPSNNImageNode * _Nullable)weights gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
- (nonnull instancetype)initWithSourceGradient:(MPSNNImageNode * _Nonnull)sourceGradient sourceImage:(MPSNNImageNode * _Nonnull)sourceImage labels:(MPSNNImageNode * _Nonnull)labels gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
- (nonnull instancetype)initWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)sourceNodes gradientState:(MPSNNGradientStateNode * _Nullable)gradientState lossDescriptor:(MPSCNNLossDescriptor * _Nonnull)descriptor isLabelsGradientFilter:(BOOL)isLabelsGradientFilter;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.15.0), ios(13.0), macCatalyst(13.0), tvos(13.0))
@interface MPSNNInitialGradientNode : MPSNNFilterNode
+ (nonnull instancetype)nodeWithSource:(MPSNNImageNode * _Nonnull)source;
- (nonnull instancetype)initWithSource:(MPSNNImageNode * _Nonnull)source;
- (MPSNNGradientFilterNode * _Nonnull)gradientFilterWithSources:(NSArray<MPSNNImageNode *> * _Nonnull)gradientImages __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
