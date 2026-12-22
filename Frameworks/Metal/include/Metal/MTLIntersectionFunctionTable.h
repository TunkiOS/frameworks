#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLFunctionHandle.h>

/// Where functions for rays are in memory.
typedef struct {
    /// The intersection function buffer.
    uint64_t intersectionFunctionBuffer;
    /// The intersection function buffer size.
    uint64_t intersectionFunctionBufferSize;
    /// How many bytes from one to the next: intersection function.
    uint64_t intersectionFunctionStride;
} MTLIntersectionFunctionBufferArguments;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLIntersectionFunctionSignature : NSUInteger;
typedef enum MTLIntersectionFunctionSignature MTLIntersectionFunctionSignature;

/// What a function for rays is given.
enum __attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0)) MTLIntersectionFunctionSignature : NSUInteger {
    /// Nothing.
    MTLIntersectionFunctionSignatureNone = 0,
    /// Instancing.
    MTLIntersectionFunctionSignatureInstancing = (1 << 0),
    /// Triangle data.
    MTLIntersectionFunctionSignatureTriangleData = (1 << 1),
    /// World space data.
    MTLIntersectionFunctionSignatureWorldSpaceData = (1 << 2),
    /// Instance motion.
    MTLIntersectionFunctionSignatureInstanceMotion API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) = (1 << 3),
    /// Primitive motion.
    MTLIntersectionFunctionSignaturePrimitiveMotion API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) = (1 << 4),
    /// Extended limits.
    MTLIntersectionFunctionSignatureExtendedLimits API_AVAILABLE(macos(12.0), ios(15.0), tvos(16.0)) = (1 << 5),
    /// Max levels.
    MTLIntersectionFunctionSignatureMaxLevels API_AVAILABLE(macos(14.0), ios(17.0)) = (1 << 6),
    /// Curve data.
    MTLIntersectionFunctionSignatureCurveData API_AVAILABLE(macos(14.0), ios(17.0)) = (1 << 7),
    /// Intersection function buffer.
    MTLIntersectionFunctionSignatureIntersectionFunctionBuffer API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 8),
    /// User data.
    MTLIntersectionFunctionSignatureUserData API_AVAILABLE(macos(26.0), ios(26.0)) = (1 << 9)
};

/// Describes a table of functions for rays.
__attribute__((visibility("default"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(16.0))
@interface MTLIntersectionFunctionTableDescriptor : NSObject <NSCopying>
/// Makes one as usual.
+ (nonnull MTLIntersectionFunctionTableDescriptor *)intersectionFunctionTableDescriptor;
/// How many there are: function.
@property (nonatomic) NSUInteger functionCount;
@end

/// Functions for rays, by number.
API_AVAILABLE(ios(14.0), macos(11.0), tvos(16.0))
@protocol MTLIntersectionFunctionTable <MTLResource>
/// Sets a buffer of the function.
- (void)setBuffer:(nullable id<MTLBuffer>)buffer offset:(NSUInteger)offset atIndex:(NSUInteger)index;
/// Sets several buffers of the function.
- (void)setBuffers:(id<MTLBuffer> _Nullable const __unsafe_unretained * _Nonnull)buffers offsets:(const NSUInteger * _Nonnull)offsets withRange:(NSRange)range;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// Sets the function at an index.
- (void)setFunction:(nullable id<MTLFunctionHandle>)function atIndex:(NSUInteger)index;
/// Sets several functions of the function.
- (void)setFunctions:(id<MTLFunctionHandle> _Nullable const __unsafe_unretained * _Nonnull)functions withRange:(NSRange)range;
/// Has rays stop at everything.
- (void)setOpaqueTriangleIntersectionFunctionWithSignature:(MTLIntersectionFunctionSignature)signature atIndex:(NSUInteger)index;
/// Has rays stop at everything.
- (void)setOpaqueTriangleIntersectionFunctionWithSignature:(MTLIntersectionFunctionSignature)signature withRange:(NSRange)range;
/// Has rays stop at everything.
- (void)setOpaqueCurveIntersectionFunctionWithSignature:(MTLIntersectionFunctionSignature)signature atIndex:(NSUInteger)index;
/// Has rays stop at everything.
- (void)setOpaqueCurveIntersectionFunctionWithSignature:(MTLIntersectionFunctionSignature)signature withRange:(NSRange)range;
/// Sets the visible function table at an index.
- (void)setVisibleFunctionTable:(nullable id<MTLVisibleFunctionTable>)functionTable atBufferIndex:(NSUInteger)bufferIndex;
/// Sets several visible function tables of the function.
- (void)setVisibleFunctionTables:(id<MTLVisibleFunctionTable> _Nullable const __unsafe_unretained * _Nonnull)functionTables withBufferRange:(NSRange)bufferRange;
@end

#ifdef __cplusplus
}
#endif
