#pragma once
#include <os/availability.h>
#import <MPSNDArray/MPSNDArrayMatrixMultiplication.h>
#import <MPSNDArray/MPSNDArrayQuantization.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayQuantizedMatrixMultiplication : MPSNDArrayMatrixMultiplication
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device leftQuantizationDescriptor:(MPSNDArrayQuantizationDescriptor * _Nullable)leftQuantizationDescriptor rightQuantizationDescriptor:(MPSNDArrayQuantizationDescriptor * _Nullable)rightQuantizationDescriptor;
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayLUTDequantize : MPSNDArrayMultiaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount __attribute__((unavailable));
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayVectorLUTDequantize : MPSNDArrayMultiaryKernel
@property (readwrite, nonatomic) NSUInteger vectorAxis;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device axis:(NSUInteger)axis __attribute__((objc_designated_initializer));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount __attribute__((unavailable));
@end

API_AVAILABLE(macos(15.0), ios(18.0), macCatalyst(18.0), tvos(18.0), visionos(2.0))
@interface MPSNDArrayAffineInt4Dequantize : MPSNDArrayMultiaryKernel
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device __attribute__((unavailable));
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device quantizationDescriptor:(MPSNDArrayAffineQuantizationDescriptor * _Nonnull)quantizationDescriptor;
- (nonnull instancetype)initWithDevice:(nonnull id<MTLDevice>)device sourceCount:(NSUInteger)sourceCount __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
