#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSGraphFFTScalingMode : NSUInteger;
typedef enum MPSGraphFFTScalingMode MPSGraphFFTScalingMode;

enum MPSGraphFFTScalingMode : NSUInteger {
    MPSGraphFFTScalingModeNone API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) __attribute__((swift_name("none"))) = 0L,
    MPSGraphFFTScalingModeSize API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)),
    MPSGraphFFTScalingModeUnitary API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
};

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface MPSGraphFFTDescriptor : MPSGraphObject <NSCopying>
@property (readwrite, nonatomic) BOOL inverse;
@property (readwrite, nonatomic) MPSGraphFFTScalingMode scalingMode;
@property (readwrite, nonatomic) BOOL roundToOddHermitean;
+ (nullable instancetype)descriptor;
@end

API_AVAILABLE(ios(17.0), macos(14.0), tvos(17.0))
@interface MPSGraph(MPSGraphFourierTransformOps)
- (nonnull MPSGraphTensor *)fastFourierTransformWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("fastFourierTransform(_:axes:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)fastFourierTransformWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("fastFourierTransform(_:axesTensor:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)realToHermiteanFFTWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("realToHermiteanFFT(_:axes:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)realToHermiteanFFTWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("realToHermiteanFFT(_:axesTensor:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)HermiteanToRealFFTWithTensor:(nonnull MPSGraphTensor *)tensor axes:(nonnull NSArray<NSNumber *> *)axes descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("HermiteanToRealFFT(_:axes:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
- (nonnull MPSGraphTensor *)HermiteanToRealFFTWithTensor:(nonnull MPSGraphTensor *)tensor axesTensor:(nonnull MPSGraphTensor *)axesTensor descriptor:(nonnull MPSGraphFFTDescriptor *)descriptor name:(NSString * _Nullable)name __attribute__((swift_name("HermiteanToRealFFT(_:axesTensor:descriptor:name:)"))) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
@end

#ifdef __cplusplus
}
#endif
