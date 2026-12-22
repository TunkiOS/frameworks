#pragma once
#include <os/availability.h>
#import <GameplayKit/GameplayKitBase.h>
#import <Foundation/Foundation.h>
#import <simd/simd.h>

@class GKGraphNode;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11))
@interface GKPath : NSObject
@property (assign, nonatomic) float radius;
@property (readonly) NSUInteger numPoints;
@property (getter=isCyclical, assign, nonatomic) BOOL cyclical;
+ (nonnull instancetype)pathWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical __attribute__((swift_private));
- (nonnull instancetype)initWithPoints:(nonnull vector_float2 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical __attribute__((swift_private));
+ (nonnull instancetype)pathWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical API_AVAILABLE(macos(10.12)) __attribute__((swift_private));
- (nonnull instancetype)initWithFloat3Points:(nonnull vector_float3 *)points count:(size_t)count radius:(float)radius cyclical:(BOOL)cyclical API_AVAILABLE(macos(10.12)) __attribute__((swift_private));
+ (nonnull instancetype)pathWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius;
- (nonnull instancetype)initWithGraphNodes:(nonnull NSArray<GKGraphNode *> *)graphNodes radius:(float)radius;
- (vector_float2)pointAtIndex:(NSUInteger)index API_DEPRECATED("No longer supported.", macos(10.11, 10.12));
- (vector_float2)float2AtIndex:(NSUInteger)index API_AVAILABLE(macos(10.12));
- (vector_float3)float3AtIndex:(NSUInteger)index API_AVAILABLE(macos(10.12));
@end

#ifdef __cplusplus
}
#endif
