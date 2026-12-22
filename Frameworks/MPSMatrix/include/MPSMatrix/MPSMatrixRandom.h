#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MPSMatrixRandomDistribution : NSUInteger;
typedef enum MPSMatrixRandomDistribution MPSMatrixRandomDistribution;

enum MPSMatrixRandomDistribution : NSUInteger {
    MPSMatrixRandomDistributionDefault API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13)) __attribute__((swift_name("default"))) = 1U,
    MPSMatrixRandomDistributionUniform API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13)) __attribute__((swift_name("uniform"))) = 2U,
    MPSMatrixRandomDistributionNormal API_AVAILABLE(macos(11.0), ios(14), macCatalyst(14), tvos(14)) __attribute__((swift_name("normal"))) = 3U
};

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSMatrixRandomDistributionDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MPSMatrixRandomDistribution distributionType;
@property (readwrite, nonatomic) float minimum;
@property (readwrite, nonatomic) float maximum;
@property (readwrite, nonatomic) float mean;
@property (readwrite, nonatomic) float standardDeviation;
+ (nonnull MPSMatrixRandomDistributionDescriptor *)uniformDistributionDescriptorWithMinimum:(float)minimum maximum:(float)maximum;
+ (nonnull MPSMatrixRandomDistributionDescriptor *)normalDistributionDescriptorWithMean:(float)mean standardDeviation:(float)standardDeviation API_AVAILABLE(macos(11.0), ios(14), macCatalyst(14), tvos(14));
+ (nonnull MPSMatrixRandomDistributionDescriptor *)normalDistributionDescriptorWithMean:(float)mean standardDeviation:(float)standardDeviation minimum:(float)minimum maximum:(float)maximum API_AVAILABLE(macos(11.0), ios(14), macCatalyst(14), tvos(14));
+ (nonnull MPSMatrixRandomDistributionDescriptor *)defaultDistributionDescriptor;
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSMatrixRandom : MPSKernel
@property (readonly, nonatomic) MPSDataType destinationDataType;
@property (readonly, nonatomic) MPSMatrixRandomDistribution distributionType;
@property (readwrite, nonatomic) NSUInteger batchStart;
@property (readwrite, nonatomic) NSUInteger batchSize;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer destinationVector:(MPSVector * _Nonnull)destinationVector __attribute__((swift_name("encode(commandBuffer:destinationVector:)")));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix __attribute__((swift_name("encode(commandBuffer:destinationMatrix:)")));
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSMatrixRandomMTGP32 : MPSMatrixRandom
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed distributionDescriptor:(MPSMatrixRandomDistributionDescriptor * _Nonnull)distributionDescriptor __attribute__((objc_designated_initializer));
- (void)synchronizeStateOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSMatrixRandomPhilox : MPSMatrixRandom
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed distributionDescriptor:(MPSMatrixRandomDistributionDescriptor * _Nonnull)distributionDescriptor __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed;
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
