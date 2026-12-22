#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphRandomDistribution : uint64_t;
typedef enum MPSGraphRandomDistribution MPSGraphRandomDistribution;

enum MPSGraphRandomDistribution : uint64_t {
    MPSGraphRandomDistributionUniform API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("uniform"))) = 0,
    MPSGraphRandomDistributionNormal API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 1L,
    MPSGraphRandomDistributionTruncatedNormal API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 2L
};
enum __attribute__((enum_extensibility(open))) MPSGraphRandomNormalSamplingMethod : uint64_t;
typedef enum MPSGraphRandomNormalSamplingMethod MPSGraphRandomNormalSamplingMethod;

enum MPSGraphRandomNormalSamplingMethod : uint64_t {
    MPSGraphRandomNormalSamplingInvCDF API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) __attribute__((swift_name("invCDF"))) = 0,
    MPSGraphRandomNormalSamplingBoxMuller API_AVAILABLE(macos(12.3), ios(15.4), tvos(15.4)) = 1L
};

@interface MPSGraphRandomOpDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) MPSGraphRandomDistribution distribution;
@property (readwrite, nonatomic) MPSDataType dataType;
@property (readwrite, nonatomic) float min;
@property (readwrite, nonatomic) float max;
@property (readwrite, nonatomic) NSInteger minInteger;
@property (readwrite, nonatomic) NSInteger maxInteger;
@property (readwrite, nonatomic) float mean;
@property (readwrite, nonatomic) float standardDeviation;
@property (readwrite, nonatomic) MPSGraphRandomNormalSamplingMethod samplingMethod;
+ (nullable instancetype)descriptorWithDistribution:(MPSGraphRandomDistribution)distribution dataType:(MPSDataType)dataType;
@end

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphRandomOps)
- (nonnull MPSGraphTensor *)randomPhiloxStateTensorWithSeed:(NSUInteger)seed name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomPhiloxStateTensorWithCounterLow:(NSUInteger)counterLow counterHigh:(NSUInteger)counterHigh key:(NSUInteger)key name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor seed:(NSUInteger)seed name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor seed:(NSUInteger)seed name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)randomTensorWithShape:(nonnull MPSShape *)shape descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)randomTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor descriptor:(nonnull MPSGraphRandomOpDescriptor *)descriptor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomUniformTensorWithShape:(nonnull MPSShape *)shape name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomUniformTensorWithShape:(nonnull MPSShape *)shape seed:(NSUInteger)seed name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor seed:(NSUInteger)seed name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)randomUniformTensorWithShape:(nonnull MPSShape *)shape stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name;
- (nonnull NSArray<MPSGraphTensor *> *)randomUniformTensorWithShapeTensor:(nonnull MPSGraphTensor *)shapeTensor stateTensor:(nonnull MPSGraphTensor *)state name:(NSString * _Nullable)name;
- (nonnull MPSGraphTensor *)dropoutTensor:(nonnull MPSGraphTensor *)tensor rate:(double)rate name:(NSString * _Nullable)name __attribute__((swift_name("dropout(_:rate:name:)")));
- (nonnull MPSGraphTensor *)dropoutTensor:(nonnull MPSGraphTensor *)tensor rateTensor:(nonnull MPSGraphTensor *)rate name:(NSString * _Nullable)name __attribute__((swift_name("dropout(_:rate:name:)")));
@end

#ifdef __cplusplus
}
#endif
