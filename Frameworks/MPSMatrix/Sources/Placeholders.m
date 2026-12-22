// Placeholder bodies for what MPSMatrix declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSMatrix/MPSMatrix.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MPSCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSMatrix: %s is not implemented\n", name);
    abort();
}


@implementation MPSMatrixBinaryKernel
- (MTLOrigin)primarySourceMatrixOrigin { Stop(__func__); }
- (void)setPrimarySourceMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (MTLOrigin)secondarySourceMatrixOrigin { Stop(__func__); }
- (void)setSecondarySourceMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (MTLOrigin)resultMatrixOrigin { Stop(__func__); }
- (void)setResultMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (NSUInteger)batchStart { Stop(__func__); }
- (void)setBatchStart:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)batchSize { Stop(__func__); }
- (void)setBatchSize:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSMatrixCopy
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device copyRows:(NSUInteger)copyRows copyColumns:(NSUInteger)copyColumns sourcesAreTransposed:(BOOL)sourcesAreTransposed destinationsAreTransposed:(BOOL)destinationsAreTransposed { Stop(__func__); }
- (NSUInteger)copyRows { Stop(__func__); }
- (NSUInteger)copyColumns { Stop(__func__); }
- (BOOL)sourcesAreTransposed { Stop(__func__); }
- (BOOL)destinationsAreTransposed { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer copyDescriptor:(MPSMatrixCopyDescriptor * _Nonnull)copyDescriptor { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer copyDescriptor:(MPSMatrixCopyDescriptor * _Nonnull)copyDescriptor rowPermuteIndices:(MPSVector * _Nullable)rowPermuteIndices rowPermuteOffset:(NSUInteger)rowPermuteOffset columnPermuteIndices:(MPSVector * _Nullable)columnPermuteIndices columnPermuteOffset:(NSUInteger)columnPermuteOffset { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixCopyDescriptor
+ (nonnull instancetype)descriptorWithSourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix offsets:(MPSMatrixCopyOffsets)offsets { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device count:(NSUInteger)count { Stop(__func__); }
- (void)setCopyOperationAtIndex:(NSUInteger)index sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix offsets:(MPSMatrixCopyOffsets)offsets { Stop(__func__); }
- (nonnull instancetype)initWithSourceMatrices:(NSArray<MPSMatrix *> * _Nonnull)sourceMatrices destinationMatrices:(NSArray<MPSMatrix *> * _Nonnull)destinationMatrices offsetVector:(MPSVector * _Nullable)offsets offset:(NSUInteger)byteOffset { Stop(__func__); }
@end

@implementation MPSMatrixDecompositionCholesky
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device lower:(BOOL)lower order:(NSUInteger)order { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix status:(id<MTLBuffer> _Nullable)status { Stop(__func__); }
@end

@implementation MPSMatrixDecompositionLU
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rows:(NSUInteger)rows columns:(NSUInteger)columns { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix pivotIndices:(MPSMatrix * _Nonnull)pivotIndices status:(id<MTLBuffer> _Nullable)status { Stop(__func__); }
@end

@implementation MPSMatrixFindTopK
- (NSUInteger)sourceRows { Stop(__func__); }
- (void)setSourceRows:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceColumns { Stop(__func__); }
- (void)setSourceColumns:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)indexOffset { Stop(__func__); }
- (void)setIndexOffset:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)numberOfTopKValues { Stop(__func__); }
- (void)setNumberOfTopKValues:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device numberOfTopKValues:(NSUInteger)numberOfTopKValues { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix resultIndexMatrix:(MPSMatrix * _Nonnull)resultIndexMatrix resultValueMatrix:(MPSMatrix * _Nonnull)resultValueMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixLogSoftMax
@end

@implementation MPSMatrixLogSoftMaxGradient
@end

@implementation MPSMatrixMultiplication
- (MTLOrigin)resultMatrixOrigin { Stop(__func__); }
- (void)setResultMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (MTLOrigin)leftMatrixOrigin { Stop(__func__); }
- (void)setLeftMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (MTLOrigin)rightMatrixOrigin { Stop(__func__); }
- (void)setRightMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (NSUInteger)batchStart { Stop(__func__); }
- (void)setBatchStart:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)batchSize { Stop(__func__); }
- (void)setBatchSize:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transposeLeft:(BOOL)transposeLeft transposeRight:(BOOL)transposeRight resultRows:(NSUInteger)resultRows resultColumns:(NSUInteger)resultColumns interiorColumns:(NSUInteger)interiorColumns alpha:(double)alpha beta:(double)beta { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device resultRows:(NSUInteger)resultRows resultColumns:(NSUInteger)resultColumns interiorColumns:(NSUInteger)interiorColumns { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer leftMatrix:(MPSMatrix * _Nonnull)leftMatrix rightMatrix:(MPSMatrix * _Nonnull)rightMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
@end

@implementation MPSMatrixRandom
- (MPSDataType)destinationDataType { Stop(__func__); }
- (MPSMatrixRandomDistribution)distributionType { Stop(__func__); }
- (NSUInteger)batchStart { Stop(__func__); }
- (void)setBatchStart:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)batchSize { Stop(__func__); }
- (void)setBatchSize:(NSUInteger)value { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer destinationVector:(MPSVector * _Nonnull)destinationVector { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer destinationMatrix:(MPSMatrix * _Nonnull)destinationMatrix { Stop(__func__); }
@end

@implementation MPSMatrixRandomDistributionDescriptor
- (MPSMatrixRandomDistribution)distributionType { Stop(__func__); }
- (void)setDistributionType:(MPSMatrixRandomDistribution)value { Stop(__func__); }
- (float)minimum { Stop(__func__); }
- (void)setMinimum:(float)value { Stop(__func__); }
- (float)maximum { Stop(__func__); }
- (void)setMaximum:(float)value { Stop(__func__); }
- (float)mean { Stop(__func__); }
- (void)setMean:(float)value { Stop(__func__); }
- (float)standardDeviation { Stop(__func__); }
- (void)setStandardDeviation:(float)value { Stop(__func__); }
+ (nonnull MPSMatrixRandomDistributionDescriptor *)uniformDistributionDescriptorWithMinimum:(float)minimum maximum:(float)maximum { Stop(__func__); }
+ (nonnull MPSMatrixRandomDistributionDescriptor *)normalDistributionDescriptorWithMean:(float)mean standardDeviation:(float)standardDeviation { Stop(__func__); }
+ (nonnull MPSMatrixRandomDistributionDescriptor *)normalDistributionDescriptorWithMean:(float)mean standardDeviation:(float)standardDeviation minimum:(float)minimum maximum:(float)maximum { Stop(__func__); }
+ (nonnull MPSMatrixRandomDistributionDescriptor *)defaultDistributionDescriptor { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSMatrixRandomMTGP32
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed distributionDescriptor:(MPSMatrixRandomDistributionDescriptor * _Nonnull)distributionDescriptor { Stop(__func__); }
- (void)synchronizeStateOnCommandBuffer:(id<MTLCommandBuffer> _Nonnull)commandBuffer { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixRandomPhilox
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed distributionDescriptor:(MPSMatrixRandomDistributionDescriptor * _Nonnull)distributionDescriptor { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device destinationDataType:(MPSDataType)destinationDataType seed:(NSUInteger)seed { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixSoftMax
- (NSUInteger)sourceRows { Stop(__func__); }
- (void)setSourceRows:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceColumns { Stop(__func__); }
- (void)setSourceColumns:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixSoftMaxGradient
- (NSUInteger)sourceRows { Stop(__func__); }
- (void)setSourceRows:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)sourceColumns { Stop(__func__); }
- (void)setSourceColumns:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer gradientMatrix:(MPSMatrix * _Nonnull)gradientMatrix forwardOutputMatrix:(MPSMatrix * _Nonnull)forwardOutputMatrix resultMatrix:(MPSMatrix * _Nonnull)resultMatrix { Stop(__func__); }
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSMatrixSolveCholesky
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device upper:(BOOL)upper order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix { Stop(__func__); }
@end

@implementation MPSMatrixSolveLU
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transpose:(BOOL)transpose order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix pivotIndices:(MPSMatrix * _Nonnull)pivotIndices solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix { Stop(__func__); }
@end

@implementation MPSMatrixSolveTriangular
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device right:(BOOL)right upper:(BOOL)upper transpose:(BOOL)transpose unit:(BOOL)unit order:(NSUInteger)order numberOfRightHandSides:(NSUInteger)numberOfRightHandSides alpha:(double)alpha { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceMatrix:(MPSMatrix * _Nonnull)sourceMatrix rightHandSideMatrix:(MPSMatrix * _Nonnull)rightHandSideMatrix solutionMatrix:(MPSMatrix * _Nonnull)solutionMatrix { Stop(__func__); }
@end

@implementation MPSMatrixUnaryKernel
- (MTLOrigin)sourceMatrixOrigin { Stop(__func__); }
- (void)setSourceMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (MTLOrigin)resultMatrixOrigin { Stop(__func__); }
- (void)setResultMatrixOrigin:(MTLOrigin)value { Stop(__func__); }
- (NSUInteger)batchStart { Stop(__func__); }
- (void)setBatchStart:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)batchSize { Stop(__func__); }
- (void)setBatchSize:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSMatrixVectorMultiplication
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device transpose:(BOOL)transpose rows:(NSUInteger)rows columns:(NSUInteger)columns alpha:(double)alpha beta:(double)beta { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device rows:(NSUInteger)rows columns:(NSUInteger)columns { Stop(__func__); }
- (void)encodeToCommandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer inputMatrix:(MPSMatrix * _Nonnull)inputMatrix inputVector:(MPSVector * _Nonnull)inputVector resultVector:(MPSVector * _Nonnull)resultVector { Stop(__func__); }
@end
