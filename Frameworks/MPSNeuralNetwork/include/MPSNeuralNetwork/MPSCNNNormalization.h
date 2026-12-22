#pragma once
#include <os/availability.h>
#import <MPSNeuralNetwork/MPSCNNKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.12), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNSpatialNormalization : MPSCNNKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNSpatialNormalizationGradient : MPSCNNGradientKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNLocalContrastNormalization : MPSCNNKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@property (readwrite, nonatomic) float p0;
@property (readwrite, nonatomic) float pm;
@property (readwrite, nonatomic) float ps;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNLocalContrastNormalizationGradient : MPSCNNGradientKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@property (readwrite, nonatomic) float p0;
@property (readwrite, nonatomic) float pm;
@property (readwrite, nonatomic) float ps;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelWidth:(NSUInteger)kernelWidth kernelHeight:(NSUInteger)kernelHeight __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSCNNCrossChannelNormalization : MPSCNNKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@property (readonly, nonatomic) NSUInteger kernelSize;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelSize:(NSUInteger)kernelSize __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.13.4), ios(11.3), macCatalyst(13.0), tvos(11.3))
@interface MPSCNNCrossChannelNormalizationGradient : MPSCNNGradientKernel
@property (readwrite, nonatomic) float alpha;
@property (readwrite, nonatomic) float beta;
@property (readwrite, nonatomic) float delta;
@property (readonly, nonatomic) NSUInteger kernelSize;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device kernelSize:(NSUInteger)kernelSize __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
