#pragma once
#include <os/availability.h>
#import <PHASE/PHASETypes.h>
#import <simd/types.h>

@class PHASEEngine;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(12.0), ios(15.0), tvos(17.0)) API_UNAVAILABLE(watchos)
@interface PHASEObject : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithEngine:(nonnull PHASEEngine *)engine __attribute__((objc_designated_initializer));
- (BOOL)addChild:(nonnull PHASEObject *)child error:(NSError * _Nullable * _Nullable)error;
- (void)removeChild:(nonnull PHASEObject *)child;
- (void)removeChildren;
@property (readonly, nonatomic, weak, nullable) PHASEObject *parent;
@property (readonly, copy, nonatomic) NSArray<PHASEObject *> * _Nonnull children;
@property (readonly, class) simd_float3 right;
@property (readonly, class) simd_float3 up;
@property (readonly, class) simd_float3 forward;
@property (assign, nonatomic) simd_float4x4 transform;
@property (assign, nonatomic) simd_float4x4 worldTransform;
@end

#ifdef __cplusplus
}
#endif
