#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MPSMatrixDecompositionStatus : int;
typedef enum MPSMatrixDecompositionStatus MPSMatrixDecompositionStatus;

enum MPSMatrixDecompositionStatus : int {
    MPSMatrixDecompositionStatusSuccess API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = 0,
    MPSMatrixDecompositionStatusFailure API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = -1,
    MPSMatrixDecompositionStatusSingular API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = -2,
    MPSMatrixDecompositionStatusNonPositiveDefinite API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0)) = -3
};

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixDecompositionLU : MPSMatrixUnaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rows:(NSUInteger)rows columns:(NSUInteger)columns;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix pivotIndices:(MPSMatrix * _Nonnull)pivotIndices status:(id<MTLBuffer> _Nullable)status __attribute__((swift_name("encode(commandBuffer:sourceMatrix:resultMatrix:pivotIndices:info:)")));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixDecompositionCholesky : MPSMatrixUnaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lower:(BOOL)lower order:(NSUInteger)order;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix status:(id<MTLBuffer> _Nullable)status __attribute__((swift_name("encode(commandBuffer:sourceMatrix:resultMatrix:status:)")));
@end

#ifdef __cplusplus
}
#endif
