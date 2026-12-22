#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphPoolingReturnIndicesMode : NSUInteger;
typedef enum MPSGraphPoolingReturnIndicesMode MPSGraphPoolingReturnIndicesMode API_AVAILABLE(macos(12.2), ios(15.3), tvos(15.3));

enum MPSGraphPoolingReturnIndicesMode : NSUInteger {
    MPSGraphPoolingReturnIndicesNone,
    MPSGraphPoolingReturnIndicesGlobalFlatten1D,
    MPSGraphPoolingReturnIndicesGlobalFlatten2D,
    MPSGraphPoolingReturnIndicesGlobalFlatten3D,
    MPSGraphPoolingReturnIndicesGlobalFlatten4D,
    MPSGraphPoolingReturnIndicesLocalFlatten1D,
    MPSGraphPoolingReturnIndicesLocalFlatten2D,
    MPSGraphPoolingReturnIndicesLocalFlatten3D,
    MPSGraphPoolingReturnIndicesLocalFlatten4D
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphPooling2DOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) NSUInteger kernelWidth;
@property (readwrite, nonatomic) NSUInteger kernelHeight;
@property (readwrite, nonatomic) NSUInteger strideInX;
@property (readwrite, nonatomic) NSUInteger strideInY;
@property (readwrite, nonatomic) NSUInteger dilationRateInX;
@property (readwrite, nonatomic) NSUInteger dilationRateInY;
@property (readwrite, nonatomic) NSUInteger paddingLeft;
@property (readwrite, nonatomic) NSUInteger paddingRight;
@property (readwrite, nonatomic) NSUInteger paddingTop;
@property (readwrite, nonatomic) NSUInteger paddingBottom;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) MPSGraphTensorNamedDataLayout dataLayout;
@property (readwrite, nonatomic) MPSGraphPoolingReturnIndicesMode returnIndicesMode API_AVAILABLE(ios(15.3), macos(12.2), tvos(15.3));
@property (readwrite, nonatomic) MPSDataType returnIndicesDataType API_AVAILABLE(ios(15.3), macos(12.2), tvos(15.3));
@property (readwrite, nonatomic) BOOL ceilMode API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readwrite, nonatomic) BOOL includeZeroPadToAverage API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY dilationRateInX:(NSUInteger)dilationRateInX dilationRateInY:(NSUInteger)dilationRateInY paddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout;
+ (nullable instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight strideInX:(NSUInteger)strideInX strideInY:(NSUInteger)strideInY paddingStyle:(MPSGraphPaddingStyle)paddingStyle dataLayout:(MPSGraphTensorNamedDataLayout)dataLayout;
- (void)setExplicitPaddingWithPaddingLeft:(NSUInteger)paddingLeft paddingRight:(NSUInteger)paddingRight paddingTop:(NSUInteger)paddingTop paddingBottom:(NSUInteger)paddingBottom;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface MPSGraphPooling4DOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull kernelSizes;
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull strides;
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull dilationRates;
@property (readwrite, copy, nonatomic) NSArray<NSNumber *> * _Nonnull paddingValues;
@property (readwrite, nonatomic) MPSGraphPaddingStyle paddingStyle;
@property (readwrite, nonatomic) BOOL ceilMode;
@property (readwrite, nonatomic) BOOL includeZeroPadToAverage;
@property (readwrite, nonatomic) MPSGraphPoolingReturnIndicesMode returnIndicesMode API_AVAILABLE(ios(15.3), macos(12.2), tvos(15.3));
@property (readwrite, nonatomic) MPSDataType returnIndicesDataType API_AVAILABLE(ios(15.3), macos(12.2), tvos(15.3));
+ (nullable instancetype)descriptorWithKernelSizes:(NSArray<NSNumber *> * _Nonnull)kernelSizes strides:(NSArray<NSNumber *> * _Nonnull)strides dilationRates:(NSArray<NSNumber *> * _Nonnull)dilationRates paddingValues:(NSArray<NSNumber *> * _Nonnull)paddingValues paddingStyle:(MPSGraphPaddingStyle)paddingStyle;
+ (nullable instancetype)descriptorWithKernelSizes:(NSArray<NSNumber *> * _Nonnull)kernelSizes paddingStyle:(MPSGraphPaddingStyle)paddingStyle;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphPoolingOps)
- (nonnull MPSGraphTensor *)maxPooling2DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)maxPooling2DReturnIndicesWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("maxPooling2DReturnIndices(_:descriptor:name:)"))) API_AVAILABLE(macos(12.2), ios(15.3), tvos(15.3));
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)maxPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)avgPooling2DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)avgPooling2DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling2DOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)maxPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("maxPooling4D(_:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull NSArray<MPSGraphTensor *> *)maxPooling4DReturnIndicesWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("maxPooling4DReturnIndices(_:descriptor:name:)"))) API_AVAILABLE(macos(12.2), ios(15.3), tvos(15.3));
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("maxPooling4DGradient(_:source:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShape:(nonnull MPSShape *)outputShape descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)maxPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient indicesTensor:(nonnull MPSGraphTensor *)indices outputShapeTensor:(nonnull MPSGraphTensor *)outputShape descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)avgPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("avgPooling4D(_:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)avgPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("avgPooling4DGradient(_:source:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)L2NormPooling4DWithSourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("L2NormPooling4D(_:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
- (nonnull MPSGraphTensor *)L2NormPooling4DGradientWithGradientTensor:(nonnull MPSGraphTensor *)gradient sourceTensor:(nonnull MPSGraphTensor *)source descriptor:(nonnull MPSGraphPooling4DOpDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("L2NormPooling4DGradient(_:source:descriptor:name:)"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
@end

#ifdef __cplusplus
}
#endif
