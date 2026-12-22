#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCConvolutionDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MLCConvolutionType convolutionType;
@property (readonly, nonatomic) NSUInteger kernelWidth __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger kernelHeight __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger inputFeatureChannelCount;
@property (readonly, nonatomic) NSUInteger outputFeatureChannelCount;
@property (readonly, nonatomic) NSUInteger strideInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger strideInY __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger dilationRateInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger dilationRateInY __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger groupCount;
@property (readonly, nonatomic) MLCPaddingPolicy paddingPolicy __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger paddingSizeInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger paddingSizeInY __attribute__((swift_private));
@property (readonly, nonatomic) BOOL isConvolutionTranspose;
@property (readonly, nonatomic) BOOL usesDepthwiseConvolution;
+ (nonnull instancetype)descriptorWithType:(MLCConvolutionType)convolutionType kernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private));
+ (nonnull instancetype)descriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount __attribute__((swift_private));
+ (nonnull instancetype)descriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private));
+ (nonnull instancetype)descriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private));
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount __attribute__((swift_name("init(transposeWithKernelWidth:kernelHeight:inputFeatureChannelCount:outputFeatureChannelCount:)")));
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__transposeWithKernelSizes:inputFeatureChannelCount:outputFeatureChannelCount:strides:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)convolutionTransposeDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount outputFeatureChannelCount:(NSUInteger)outputFeatureChannelCount groupCount:(NSUInteger)groupCount strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__transposeWithKernelSizes:inputFeatureChannelCount:outputFeatureChannelCount:groupCount:strides:dilationRates:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier __attribute__((swift_name("init(depthwiseWithKernelWidth:kernelHeight:inputFeatureChannelCount:channelMultiplier:)")));
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__depthwiseWithKernelSizes:inputFeatureChannelCount:channelMultiplier:strides:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)depthwiseConvolutionDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes inputFeatureChannelCount:(NSUInteger)inputFeatureChannelCount channelMultiplier:(NSUInteger)channelMultiplier strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__depthwiseWithKernelSizes:inputFeatureChannelCount:channelMultiplier:strides:dilationRates:paddingPolicy:paddingSizes:)")));
@end

#ifdef __cplusplus
}
#endif
