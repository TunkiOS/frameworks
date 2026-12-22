#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>

@class GKGraphNode;

#ifdef __cplusplus
extern "C" {
#endif

/// Points in a row, and how wide the way along them is, for agents to follow.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKPath : NSObject
/// How far from the line an agent may be and still be on the path.
@property (assign, nonatomic) float radius;
/// How many points there are.
@property (readonly) NSUInteger numPoints;
/// Whether the last point leads to the first.
@property (getter=isCyclical, assign, nonatomic) BOOL cyclical;
/// Makes a path of points on a plane, at least two.
+ (nonnull instancetype)pathWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// Makes a path of points on a plane, at least two.
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// Makes a path of points in space, at least two.
+ (nonnull instancetype)pathWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical API_AVAILABLE(macos(10.12)) __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// Makes a path of points in space, at least two.
- (nonnull instancetype)initWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical API_AVAILABLE(macos(10.12)) __attribute__((swift_private)) NS_REFINED_FOR_SWIFT;
/// Makes a path of nodes that have points, such as what a graph found.
+ (nonnull instancetype)pathWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius;
/// Makes a path of nodes that have points, such as what a graph found.
- (nonnull instancetype)initWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius;
/// A point on the plane. `float2AtIndex:` has taken its place.
- (vector_float2)pointAtIndex:(NSUInteger)index API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
/// A point on the plane.
- (vector_float2)float2AtIndex:(NSUInteger)index API_AVAILABLE(macos(10.12));
/// A point in space.
- (vector_float3)float3AtIndex:(NSUInteger)index API_AVAILABLE(macos(10.12));
@end

#ifdef __cplusplus
}
#endif
