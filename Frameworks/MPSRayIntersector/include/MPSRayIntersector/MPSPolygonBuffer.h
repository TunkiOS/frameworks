#pragma once
#include <os/availability.h>
#import <MPSRayIntersector/MPSAccelerationStructure.h>

#ifdef __cplusplus
extern "C" {
#endif

API_DEPRECATED("No longer supported.", macos(10.15, 14.0), ios(13.0, 17.0), macCatalyst(13.0, 17.0), tvos(13.0, 17.0))
@interface MPSPolygonBuffer : NSObject <NSCopying, NSSecureCoding>
- (nonnull instancetype)init __attribute__((objc_designated_initializer));
- (nullable instancetype)initWithCoder:(NSCoder * _Nonnull)aDecoder __attribute__((objc_designated_initializer));
+ (nonnull instancetype)polygonBuffer;
- (nonnull instancetype)copyWithZone:(nullable NSZone *)zone;
@property (retain, nonatomic) id<MTLBuffer> _Nullable vertexBuffer;
@property (nonatomic) NSUInteger vertexBufferOffset;
@property (retain, nonatomic) id<MTLBuffer> _Nullable indexBuffer;
@property (nonatomic) NSUInteger indexBufferOffset;
@property (retain, nonatomic) id<MTLBuffer> _Nullable maskBuffer;
@property (nonatomic) NSUInteger maskBufferOffset;
@property (nonatomic) NSUInteger polygonCount;
@end

#ifdef __cplusplus
}
#endif
