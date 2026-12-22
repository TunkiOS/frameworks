#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSPolygonAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0))
@interface MPSQuadrilateralAccelerationStructure : MPSPolygonAccelerationStructure
@property (nonatomic) NSUInteger quadrilateralCount;
@end

#ifdef __cplusplus
}
#endif
