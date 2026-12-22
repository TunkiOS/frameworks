#pragma once
#include <os/availability.h>
#import <MetalPerformanceShadersGraph/MPSGraphCore.h>

@class MPSGraphOperation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface MPSGraphTensor : MPSGraphObject <NSCopying>
@property (readonly, copy, nonatomic, nullable) MPSShape *shape;
@property (readonly, nonatomic) MPSDataType dataType;
@property (readonly, nonatomic, nonnull) MPSGraphOperation *operation;
- (nonnull instancetype)init __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
