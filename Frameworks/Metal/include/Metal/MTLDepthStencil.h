#pragma once
#include <os/availability.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLCompareFunction : NSUInteger;
typedef enum MTLCompareFunction MTLCompareFunction;

/// When a comparison is met.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLCompareFunction : NSUInteger {
    /// Never.
    MTLCompareFunctionNever = 0,
    /// If the new value is less.
    MTLCompareFunctionLess = 1,
    /// If both are equal.
    MTLCompareFunctionEqual = 2,
    /// If the new value is less or equal.
    MTLCompareFunctionLessEqual = 3,
    /// If the new value is greater.
    MTLCompareFunctionGreater = 4,
    /// If they differ.
    MTLCompareFunctionNotEqual = 5,
    /// If the new value is greater or equal.
    MTLCompareFunctionGreaterEqual = 6,
    /// Always.
    MTLCompareFunctionAlways = 7
};
enum __attribute__((enum_extensibility(open))) MTLStencilOperation : NSUInteger;
typedef enum MTLStencilOperation MTLStencilOperation;

/// What to do with the stencil's value.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLStencilOperation : NSUInteger {
    /// Keep.
    MTLStencilOperationKeep = 0,
    /// Zero.
    MTLStencilOperationZero = 1,
    /// Replace.
    MTLStencilOperationReplace = 2,
    /// Increment clamp.
    MTLStencilOperationIncrementClamp = 3,
    /// Decrement clamp.
    MTLStencilOperationDecrementClamp = 4,
    /// Invert.
    MTLStencilOperationInvert = 5,
    /// Increment wrap.
    MTLStencilOperationIncrementWrap = 6,
    /// Decrement wrap.
    MTLStencilOperationDecrementWrap = 7
};

/// Describes what to do with the stencil.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLStencilDescriptor : NSObject <NSCopying>
/// The stencil compare function.
@property (nonatomic) MTLCompareFunction stencilCompareFunction;
/// The stencil failure operation.
@property (nonatomic) MTLStencilOperation stencilFailureOperation;
/// The depth failure operation.
@property (nonatomic) MTLStencilOperation depthFailureOperation;
/// The depth stencil pass operation.
@property (nonatomic) MTLStencilOperation depthStencilPassOperation;
/// The read mask.
@property (nonatomic) uint32_t readMask;
/// The write mask.
@property (nonatomic) uint32_t writeMask;
@end

/// Describes what to do with depth and stencil.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLDepthStencilDescriptor : NSObject <NSCopying>
/// The depth compare function.
@property (nonatomic) MTLCompareFunction depthCompareFunction;
/// Whether this is on: depth write.
@property (getter=isDepthWriteEnabled, nonatomic) BOOL depthWriteEnabled;
/// The front face stencil.
@property (copy, nonatomic, null_resettable) MTLStencilDescriptor *frontFaceStencil;
/// The back face stencil.
@property (copy, nonatomic, null_resettable) MTLStencilDescriptor *backFaceStencil;
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
@end

/// What to do with depth and stencil, ready to use.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLDepthStencilState <NSObject>
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(26.0), macos(26.0));
@end

#ifdef __cplusplus
}
#endif
