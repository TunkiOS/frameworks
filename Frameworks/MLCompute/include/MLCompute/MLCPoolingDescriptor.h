#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <MLCompute/MLCDefines.h>
#import <MLCompute/MLCTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(11.0, 14.3), ios(14.0, 17.4), tvos(14.0, 17.4))
@interface MLCPoolingDescriptor : NSObject <NSCopying>
@property (readonly, nonatomic) MLCPoolingType poolingType __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger kernelWidth __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger kernelHeight __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger strideInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger strideInY __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger dilationRateInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger dilationRateInY __attribute__((swift_private));
@property (readonly, nonatomic) MLCPaddingPolicy paddingPolicy __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger paddingSizeInX __attribute__((swift_private));
@property (readonly, nonatomic) NSUInteger paddingSizeInY __attribute__((swift_private));
@property (readonly, nonatomic) BOOL countIncludesPadding __attribute__((swift_private));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)poolingDescriptorWithType:(MLCPoolingType)poolingType kernelSize:(NSUInteger)kernelSize stride:(NSUInteger)stride __attribute__((swift_private));
+ (nonnull instancetype)maxPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__maxPoolingWithKernelSizes:strides:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)maxPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__maxPoolingWithKernelSizes:strides:dilationRates:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)averagePoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes countIncludesPadding:(BOOL)countIncludesPadding __attribute__((swift_private)) __attribute__((swift_name("init(__averagePoolingWithKernelSizes:strides:paddingPolicy:paddingSizes:countIncludesPadding:)")));
+ (nonnull instancetype)averagePoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes countIncludesPadding:(BOOL)countIncludesPadding __attribute__((swift_private)) __attribute__((swift_name("init(__averagePoolingWithKernelSizes:strides:dilationRates:paddingPolicy:paddingSizes:countIncludesPadding:)")));
+ (nonnull instancetype)l2NormPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__l2NormPoolingWithKernelSizes:strides:paddingPolicy:paddingSizes:)")));
+ (nonnull instancetype)l2NormPoolingDescriptorWithKernelSizes:(nonnull NSArray<NSNumber *> *)kernelSizes strides:(nonnull NSArray<NSNumber *> *)strides dilationRates:(nonnull NSArray<NSNumber *> *)dilationRates paddingPolicy:(MLCPaddingPolicy)paddingPolicy paddingSizes:(NSArray<NSNumber *> * _Nullable)paddingSizes __attribute__((swift_private)) __attribute__((swift_name("init(__l2NormPoolingWithKernelSizes:strides:dilationRates:paddingPolicy:paddingSizes:)")));
@end

#ifdef __cplusplus
}
#endif
