// Placeholder bodies for what MPSNDArray declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MPSNDArray/MPSNDArray.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"MPSCore\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MPSNDArray: %s is not implemented\n", name);
    abort();
}


@implementation MPSNDArrayAffineInt4Dequantize
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device quantizationDescriptor:(MPSNDArrayAffineQuantizationDescriptor * _Nonnull)quantizationDescriptor { Stop(__func__); }
@end

@implementation MPSNDArrayAffineQuantizationDescriptor
- (BOOL)hasZeroPoint { Stop(__func__); }
- (void)setHasZeroPoint:(BOOL)value { Stop(__func__); }
- (BOOL)hasMinValue { Stop(__func__); }
- (void)setHasMinValue:(BOOL)value { Stop(__func__); }
- (_Bool)implicitZeroPoint { Stop(__func__); }
- (void)setImplicitZeroPoint:(_Bool)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType hasZeroPoint:(BOOL)hasZeroPoint hasMinValue:(BOOL)hasMinValue { Stop(__func__); }
@end

@implementation MPSNDArrayBinaryKernel
- (MPSNDArrayOffsets)primaryOffsets { Stop(__func__); }
- (MPSImageEdgeMode)primaryEdgeMode { Stop(__func__); }
- (MPSNDArraySizes)primaryKernelSizes { Stop(__func__); }
- (MPSNDArrayOffsets)primaryStrides { Stop(__func__); }
- (MPSNDArraySizes)primaryDilationRates { Stop(__func__); }
- (MPSNDArrayOffsets)secondaryOffsets { Stop(__func__); }
- (MPSImageEdgeMode)secondaryEdgeMode { Stop(__func__); }
- (MPSNDArraySizes)secondaryKernelSizes { Stop(__func__); }
- (MPSNDArrayOffsets)secondaryStrides { Stop(__func__); }
- (MPSNDArraySizes)secondaryDilationRates { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
@end

@implementation MPSNDArrayBinaryPrimaryGradientKernel
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
@end

@implementation MPSNDArrayBinarySecondaryGradientKernel
- (nonnull instancetype)initWithDevice:(id<MTLDevice> _Nonnull)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf primarySourceArray:(MPSNDArray * _Nonnull)primarySourceArray secondarySourceArray:(MPSNDArray * _Nonnull)secondarySourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
@end

@implementation MPSNDArrayGather
- (NSUInteger)axis { Stop(__func__); }
- (void)setAxis:(NSUInteger)value { Stop(__func__); }
@end

@implementation MPSNDArrayGatherGradient
@end

@implementation MPSNDArrayGatherGradientState
@end

@implementation MPSNDArrayGradientState
@end

@implementation MPSNDArrayIdentity
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nullable)reshapeWithCommandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray shape:(MPSShape * _Nonnull)shape destinationArray:(MPSNDArray * _Nullable)destinationArray { Stop(__func__); }
- (MPSNDArray * _Nullable)reshapeWithCommandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes destinationArray:(MPSNDArray * _Nullable)destinationArray { Stop(__func__); }
- (MPSNDArray * _Nullable)reshapeWithCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray shape:(MPSShape * _Nonnull)shape destinationArray:(MPSNDArray * _Nullable)destinationArray { Stop(__func__); }
- (MPSNDArray * _Nullable)reshapeWithCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(id<MTLCommandBuffer> _Nullable)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(NSUInteger * _Nonnull)dimensionSizes destinationArray:(MPSNDArray * _Nullable)destinationArray { Stop(__func__); }
- (nullable MPSNDArray *)reshapeWithSourceArray:(nonnull MPSNDArray *)sourceArray shape:(nonnull MPSShape *)shape { Stop(__func__); }
- (void)reshapeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray shape:(nonnull MPSShape *)shape destinationArray:(nonnull MPSNDArray *)destinationArray { Stop(__func__); }
- (void)reshapeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray dimensionCount:(NSUInteger)numberOfDimensions dimensionSizes:(nonnull NSUInteger *)dimensionSizes destinationArray:(nonnull MPSNDArray *)destinationArray { Stop(__func__); }
@end

@implementation MPSNDArrayLUTDequantize
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
@end

@implementation MPSNDArrayLUTQuantizationDescriptor
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType { Stop(__func__); }
- (nonnull instancetype)initWithDataType:(MPSDataType)quantizationDataType vectorAxis:(NSUInteger)vectorAxis { Stop(__func__); }
@end

@implementation MPSNDArrayMatrixMultiplication
- (double)alpha { Stop(__func__); }
- (void)setAlpha:(double)value { Stop(__func__); }
- (double)beta { Stop(__func__); }
- (void)setBeta:(double)value { Stop(__func__); }
@end

@implementation MPSNDArrayMultiaryBase
- (MPSNDArrayOffsets)offsetsAtSourceIndex:(NSUInteger)sourceIndex { Stop(__func__); }
- (MPSImageEdgeMode)edgeModeAtSourceIndex:(NSUInteger)sourceIndex { Stop(__func__); }
- (MPSNDArraySizes)kernelSizesForSourceIndex:(NSUInteger)sourceIndex { Stop(__func__); }
- (MPSNDArrayOffsets)stridesForSourceIndex:(NSUInteger)sourceIndex { Stop(__func__); }
- (MPSNDArraySizes)dilationRatesForSourceIndex:(NSUInteger)sourceIndex { Stop(__func__); }
- (id<MPSNDArrayAllocator>)destinationArrayAllocator { Stop(__func__); }
- (void)setDestinationArrayAllocator:(id<MPSNDArrayAllocator>)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (void)encodeWithCoder:(NSCoder * _Nonnull)coder { Stop(__func__); }
- (nonnull instancetype)copyWithZone:(NSZone * _Nullable)zone device:(nullable id<MTLDevice>)device { Stop(__func__); }
- (MPSState * _Nullable)resultStateForSourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays sourceStates:(NSArray<MPSState *> * _Nullable)sourceStates destinationArray:(MPSNDArray * _Nonnull)destinationArray { Stop(__func__); }
- (MPSNDArrayDescriptor * _Nonnull)destinationArrayDescriptorForSourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceState:(MPSState * _Nullable)state { Stop(__func__); }
@end

@implementation MPSNDArrayMultiaryGradientKernel
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count sourceGradientIndex:(NSUInteger)sourceGradientIndex { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sources sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
@end

@implementation MPSNDArrayMultiaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)count { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArrays:(NSArray<MPSNDArray *> * _Nonnull)sourceArrays resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
- (void)encodeToCommandEncoder:(id<MTLComputeCommandEncoder> _Nullable)encoder commandBuffer:(nonnull id<MTLCommandBuffer>)commandBuffer sourceArrays:(nonnull NSArray<MPSNDArray *> *)sourceArrays destinationArray:(nonnull MPSNDArray *)destination { Stop(__func__); }
- (void)encodeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArrays:(nonnull NSArray<MPSNDArray *> *)sourceArrays destinationArray:(nonnull MPSNDArray *)destination { Stop(__func__); }
@end

@implementation MPSNDArrayQuantizationDescriptor
- (MPSDataType)quantizationDataType { Stop(__func__); }
- (MPSNDArrayQuantizationScheme)quantizationScheme { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MPSNDArrayQuantizedMatrixMultiplication
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device leftQuantizationDescriptor:(MPSNDArrayQuantizationDescriptor * _Nullable)leftQuantizationDescriptor rightQuantizationDescriptor:(MPSNDArrayQuantizationDescriptor * _Nullable)rightQuantizationDescriptor { Stop(__func__); }
@end

@implementation MPSNDArrayStridedSlice
- (MPSNDArrayOffsets)strides { Stop(__func__); }
- (void)setStrides:(MPSNDArrayOffsets)value { Stop(__func__); }
@end

@implementation MPSNDArrayStridedSliceGradient
@end

@implementation MPSNDArrayUnaryGradientKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray sourceGradient:(MPSNDArray * _Nonnull)gradient gradientState:(MPSState * _Nonnull)state destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
@end

@implementation MPSNDArrayUnaryKernel
- (MPSNDArrayOffsets)offsets { Stop(__func__); }
- (MPSImageEdgeMode)edgeMode { Stop(__func__); }
- (MPSNDArraySizes)kernelSizes { Stop(__func__); }
- (MPSNDArrayOffsets)strides { Stop(__func__); }
- (MPSNDArraySizes)dilationRates { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (nonnull instancetype)initWithCoder:(NSCoder * _Nonnull)coder device:(nonnull id<MTLDevice>)device { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
- (MPSNDArray * _Nonnull)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray resultState:(MPSState * _Nullable * _Nullable)outGradientState outputStateIsTemporary:(BOOL)outputStateIsTemporary { Stop(__func__); }
- (void)encodeToCommandBuffer:(id<MTLCommandBuffer> _Nonnull)cmdBuf sourceArray:(MPSNDArray * _Nonnull)sourceArray resultState:(MPSState * _Nullable)outGradientState destinationArray:(MPSNDArray * _Nonnull)destination { Stop(__func__); }
- (void)encodeWithMTL4CommandEncoder:(nonnull id<MTL4ComputeCommandEncoder>)encoder sourceArray:(nonnull MPSNDArray *)sourceArray destinationArray:(nonnull MPSNDArray *)destination { Stop(__func__); }
@end

@implementation MPSNDArrayVectorLUTDequantize
- (NSUInteger)vectorAxis { Stop(__func__); }
- (void)setVectorAxis:(NSUInteger)value { Stop(__func__); }
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device axis:(NSUInteger)axis { Stop(__func__); }
@end
