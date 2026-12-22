#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraph.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0))
@interface MPSGraph(MPSGraphSortOps)
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis descending:(BOOL)descending name:(NSString * _Nullable)name __attribute__((swift_name("sort(_:axis:descending:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor descending:(BOOL)descending name:(NSString * _Nullable)name __attribute__((swift_name("sort(_:axisTensor:descending:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("sort(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)sortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("sort(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis descending:(BOOL)descending name:(NSString * _Nullable)name __attribute__((swift_name("argSort(_:axis:descending:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor descending:(BOOL)descending name:(NSString * _Nullable)name __attribute__((swift_name("argSort(_:axisTensor:descending:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axis:(NSInteger)axis name:(NSString * _Nullable)name __attribute__((swift_name("argSort(_:axis:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
- (nonnull MPSGraphTensor *)argSortWithTensor:(nonnull MPSGraphTensor *)tensor axisTensor:(nonnull MPSGraphTensor *)axisTensor name:(NSString * _Nullable)name __attribute__((swift_name("argSort(_:axisTensor:name:)"))) API_AVAILABLE(macos(13.0), ios(16.1), tvos(16.1));
@end

#ifdef __cplusplus
}
#endif
