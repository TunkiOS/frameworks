#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSPolygonAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.14, 14.0), ios(12.0, 17.0), macCatalyst(13.0, 17.0), tvos(12.0, 17.0))
@interface MPSTriangleAccelerationStructure : MPSPolygonAccelerationStructure
@property (nonatomic) NSUInteger triangleCount;
@end

#ifdef __cplusplus
}
#endif
