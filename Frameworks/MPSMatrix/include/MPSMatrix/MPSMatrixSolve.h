#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixSolveTriangular : MPSMatrixBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device right:(BOOL)right upper:(BOOL)upper transpose:(BOOL)transpose unit:(BOOL)unit order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides alpha:(double)alpha;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix __attribute__((swift_name("encode(commandBuffer:sourceMatrix:rightHandSideMatrix:solutionMatrix:)")));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixSolveLU : MPSMatrixBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transpose:(BOOL)transpose order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix pivotIndices:(MPSMatrix * _Nonnull)pivotIndices solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix __attribute__((swift_name("encode(commandBuffer:sourceMatrix:rightHandSideMatrix:pivotIndices:solutionMatrix:)")));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixSolveCholesky : MPSMatrixBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device upper:(BOOL)upper order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides;
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix __attribute__((swift_name("encode(commandBuffer:sourceMatrix:rightHandSideMatrix:solutionMatrix:)")));
@end

#ifdef __cplusplus
}
#endif
