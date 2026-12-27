#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLDevice.h>
#import <Metal/MTLDepthStencil.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLSamplerMinMagFilter : NSUInteger;
typedef enum MTLSamplerMinMagFilter MTLSamplerMinMagFilter;

/// What is between pixels.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerMinMagFilter : NSUInteger {
    /// Nearest.
    MTLSamplerMinMagFilterNearest = 0,
    /// Linear.
    MTLSamplerMinMagFilterLinear = 1
};
enum __attribute__((enum_extensibility(open))) MTLSamplerMipFilter : NSUInteger;
typedef enum MTLSamplerMipFilter MTLSamplerMipFilter;

/// What is between two sizes of an image.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerMipFilter : NSUInteger {
    /// Not mipmapped.
    MTLSamplerMipFilterNotMipmapped = 0,
    /// Nearest.
    MTLSamplerMipFilterNearest = 1,
    /// Linear.
    MTLSamplerMipFilterLinear = 2
};
enum __attribute__((enum_extensibility(open))) MTLSamplerAddressMode : NSUInteger;
typedef enum MTLSamplerAddressMode MTLSamplerAddressMode;

/// What is outside of an image.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLSamplerAddressMode : NSUInteger {
    /// Clamp to edge.
    MTLSamplerAddressModeClampToEdge = 0,
    /// Mirror clamp to edge.
    MTLSamplerAddressModeMirrorClampToEdge API_AVAILABLE(macos(10.11), ios(14.0), tvos(16.0)) = 1,
    /// Repeat.
    MTLSamplerAddressModeRepeat = 2,
    /// Mirror repeat.
    MTLSamplerAddressModeMirrorRepeat = 3,
    /// Clamp to zero.
    MTLSamplerAddressModeClampToZero = 4,
    /// Clamp to border color.
    MTLSamplerAddressModeClampToBorderColor API_AVAILABLE(macos(10.12), ios(14.0), tvos(16.0)) = 5
};
enum __attribute__((enum_extensibility(open))) MTLSamplerBorderColor : NSUInteger;
typedef enum MTLSamplerBorderColor MTLSamplerBorderColor;

/// The color around an image.
enum API_AVAILABLE(macos(10.12), ios(14.0), tvos(16.0)) MTLSamplerBorderColor : NSUInteger {
    /// Transparent black.
    MTLSamplerBorderColorTransparentBlack = 0,
    /// Opaque black.
    MTLSamplerBorderColorOpaqueBlack = 1,
    /// Opaque white.
    MTLSamplerBorderColorOpaqueWhite = 2
};
enum __attribute__((enum_extensibility(open))) MTLSamplerReductionMode : NSUInteger;
typedef enum MTLSamplerReductionMode MTLSamplerReductionMode;

/// How pixels become one.
enum API_AVAILABLE(macos(26.0), ios(26.0)) MTLSamplerReductionMode : NSUInteger {
    /// Weighted average.
    MTLSamplerReductionModeWeightedAverage = 0,
    /// Minimum.
    MTLSamplerReductionModeMinimum = 1,
    /// Maximum.
    MTLSamplerReductionModeMaximum = 2
};

/// Describes how to read a texture.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLSamplerDescriptor : NSObject <NSCopying>
/// The min filter.
@property (nonatomic) MTLSamplerMinMagFilter minFilter;
/// The mag filter.
@property (nonatomic) MTLSamplerMinMagFilter magFilter;
/// The mip filter.
@property (nonatomic) MTLSamplerMipFilter mipFilter;
/// The most there can be: anisotropy.
@property (nonatomic) NSUInteger maxAnisotropy;
/// The s address mode.
@property (nonatomic) MTLSamplerAddressMode sAddressMode;
/// The t address mode.
@property (nonatomic) MTLSamplerAddressMode tAddressMode;
/// The r address mode.
@property (nonatomic) MTLSamplerAddressMode rAddressMode;
/// The border color.
@property (nonatomic) MTLSamplerBorderColor borderColor API_AVAILABLE(ios(14.0), macos(10.12), tvos(16.0));
/// The reduction mode.
@property (nonatomic) MTLSamplerReductionMode reductionMode API_AVAILABLE(ios(26.0), macos(26.0));
/// Whether this is so: normalized coordinates.
@property (nonatomic) BOOL normalizedCoordinates;
/// The lod min clamp.
@property (nonatomic) float lodMinClamp;
/// The lod max clamp.
@property (nonatomic) float lodMaxClamp;
/// Whether this is so: lod average.
@property (nonatomic) BOOL lodAverage API_AVAILABLE(ios(9.0), macCatalyst(14.0), macos(11.0));
/// The lod bias.
@property (nonatomic) float lodBias API_AVAILABLE(ios(26.0), macos(26.0));
/// The compare function.
@property (nonatomic) MTLCompareFunction compareFunction API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether it can do this: argument buffers.
@property (nonatomic) BOOL supportArgumentBuffers API_AVAILABLE(ios(11.0), macos(10.13));
/// A name for looking at later.
@property (copy, nonatomic, nullable) NSString *label;
@end

/// How to read a texture, ready to use.
API_AVAILABLE(ios(8.0), macos(10.11))
NS_SWIFT_SENDABLE
@protocol MTLSamplerState <NSObject>
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
@end

#ifdef __cplusplus
}
#endif
