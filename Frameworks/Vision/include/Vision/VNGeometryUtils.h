#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#import <simd/simd.h>
#import <Vision/VNDefines.h>
#import <Vision/VNTypes.h>
#import <Vision/VNGeometry.h>

@class VNContour;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNGeometryUtils : NSObject
+ (nullable VNCircle *)boundingCircleForContour:(nonnull VNContour *)contour error:(NSError * _Nullable * _Nullable)error;
+ (nullable VNCircle *)boundingCircleForPoints:(nonnull NSArray<VNPoint *> *)points error:(NSError * _Nullable * _Nullable)error;
+ (nullable VNCircle *)boundingCircleForSIMDPoints:(nonnull const simd_float2 *)points pointCount:(NSInteger)pointCount error:(NSError * _Nullable * _Nullable)error;
+ (BOOL)calculateArea:(nonnull double *)area forContour:(nonnull VNContour *)contour orientedArea:(BOOL)orientedArea error:(NSError * _Nullable * _Nullable)error;
+ (BOOL)calculatePerimeter:(nonnull double *)perimeter forContour:(nonnull VNContour *)contour error:(NSError * _Nullable * _Nullable)error;
@end

#ifdef __cplusplus
}
#endif
