#pragma once
#include <os/availability.h>
#import <MPSCore/MPSKernel.h>
#import <MPSMatrix/MPSMatrixTypes.h>
#import <MPSCore/MPSNDArray.h>
#import <MPSNDArray/MPSNDArrayKernel.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13), macCatalyst(13), tvos(13))
@interface MPSNDArrayMatrixMultiplication : MPSNDArrayMultiaryKernel
@property (readwrite, nonatomic) double alpha;
@property (readwrite, nonatomic) double beta;
@end

#ifdef __cplusplus
}
#endif
