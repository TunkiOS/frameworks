#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphCumulativeOps)
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeSum(_:axis:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeSum(_:axisTensor:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeSum(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeSumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeSum(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeProduct(_:axis:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeProduct(_:axisTensor:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeProduct(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeProductWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeProduct(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMinimum(_:axis:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMinimum(_:axisTensor:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMinimum(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMinimumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMinimum(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMaximum(_:axis:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor exclusive:(BOOL)exclusive reverse:(BOOL)reverse name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMaximum(_:axisTensor:exclusive:reverse:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMaximum(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)cumulativeMaximumWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("cumulativeMaximum(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
@end

#ifdef __cplusplus
}
#endif
