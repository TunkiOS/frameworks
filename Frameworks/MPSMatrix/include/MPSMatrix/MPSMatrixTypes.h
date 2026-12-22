#pragma once
#include <os/availability.h>
#import <stdint.h>
#import <MPSCore/MPSKernel.h>
#import <MPSCore/MPSCoreTypes.h>
#import <MPSCore/MPSKernelTypes.h>
#import <MPSCore/MPSMatrix.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixUnaryKernel : MPSKernel
@property (readwrite, nonatomic) MTLOrigin sourceMatrixOrigin;
@property (readwrite, nonatomic) MTLOrigin resultMatrixOrigin;
@property (readwrite, nonatomic) NSUInteger batchStart;
@property (readwrite, nonatomic) NSUInteger batchSize;
@end

API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.0), tvos(11.0))
@interface MPSMatrixBinaryKernel : MPSKernel
@property (readwrite, nonatomic) MTLOrigin primarySourceMatrixOrigin;
@property (readwrite, nonatomic) MTLOrigin secondarySourceMatrixOrigin;
@property (readwrite, nonatomic) MTLOrigin resultMatrixOrigin;
@property (readwrite, nonatomic) NSUInteger batchStart;
@property (readwrite, nonatomic) NSUInteger batchSize;
@end

#ifdef __cplusplus
}
#endif
