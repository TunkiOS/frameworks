#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>
#import <MPSCore/MPSNDArray.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(10.0), macCatalyst(13.0), tvos(10.0))
@interface MPSMatrixMultiplication : MPSKernel
@property (readwrite, nonatomic) MTLOrigin resultMatrixOrigin;
@property (readwrite, nonatomic) MTLOrigin leftMatrixOrigin;
@property (readwrite, nonatomic) MTLOrigin rightMatrixOrigin;
@property (readwrite, nonatomic) NSUInteger batchStart;
@property (readwrite, nonatomic) NSUInteger batchSize;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transposeLeft:(BOOL)transposeLeft transposeRight:(BOOL)transposeRight resultRows:(NSUInteger)resultRows resultColumns:(NSUInteger)resultColumns interiorColumns:(NSUInteger)interiorColumns alpha:(double)alpha beta:(double)beta;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultRows:(NSUInteger)resultRows resultColumns:(NSUInteger)resultColumns interiorColumns:(NSUInteger)interiorColumns API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer leftMatrix:(MPSMatrix * _Nonnull)leftMatrix rightMatrix:(MPSMatrix * _Nonnull)rightMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix __attribute__((swift_name("encode(commandBuffer:leftMatrix:rightMatrix:resultMatrix:)")));
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixVectorMultiplication : MPSMatrixBinaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transpose:(BOOL)transpose rows:(NSUInteger)rows columns:(NSUInteger)columns alpha:(double)alpha beta:(double)beta;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rows:(NSUInteger)rows columns:(NSUInteger)columns;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix inputVector:(MPSVector * _Nonnull)inputVector resultVector:(MPSVector * _Nonnull)resultVector __attribute__((swift_name("encode(commandBuffer:inputMatrix:inputVector:resultVector:)")));
@end

#ifdef __cplusplus
}
#endif
