#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLBuffer.h>
#import <Metal/MTLTypes.h>
#import <IOSurface/IOSurfaceRef.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLTextureType : NSUInteger;
typedef enum MTLTextureType MTLTextureType;

/// What shape a texture has.
enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLTextureType : NSUInteger {
    /// 1 d.
    MTLTextureType1D = 0,
    /// 1 d array.
    MTLTextureType1DArray = 1,
    /// 2 d.
    MTLTextureType2D = 2,
    /// 2 d array.
    MTLTextureType2DArray = 3,
    /// 2 d multisample.
    MTLTextureType2DMultisample = 4,
    /// Cube.
    MTLTextureTypeCube = 5,
    /// Cube array.
    MTLTextureTypeCubeArray API_AVAILABLE(macos(10.11), ios(11.0)) = 6,
    /// 3 d.
    MTLTextureType3D = 7,
    /// 2 d multisample array.
    MTLTextureType2DMultisampleArray API_AVAILABLE(macos(10.14), ios(14.0), tvos(16.0)) = 8,
    /// Texture buffer.
    MTLTextureTypeTextureBuffer API_AVAILABLE(macos(10.14), ios(12.0)) = 9
};
enum __attribute__((enum_extensibility(open))) MTLTextureSwizzle : uint8_t;
typedef enum MTLTextureSwizzle MTLTextureSwizzle;

/// Which part of a pixel is read.
enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLTextureSwizzle : uint8_t {
    /// Zero.
    MTLTextureSwizzleZero = 0,
    /// One.
    MTLTextureSwizzleOne = 1,
    /// Red.
    MTLTextureSwizzleRed = 2,
    /// Green.
    MTLTextureSwizzleGreen = 3,
    /// Blue.
    MTLTextureSwizzleBlue = 4,
    /// Alpha.
    MTLTextureSwizzleAlpha = 5
};

/// Which part of a pixel is read as which.
typedef struct {
    /// The red.
    MTLTextureSwizzle red;
    /// The green.
    MTLTextureSwizzle green;
    /// The blue.
    MTLTextureSwizzle blue;
    /// The alpha.
    MTLTextureSwizzle alpha;
} MTLTextureSwizzleChannels API_AVAILABLE(macos(10.15), ios(13.0));
/// Says which part of a pixel is read as which.
NS_INLINE MTLTextureSwizzleChannels MTLTextureSwizzleChannelsMake(MTLTextureSwizzle r, MTLTextureSwizzle g, MTLTextureSwizzle b, MTLTextureSwizzle a) {
    return (MTLTextureSwizzleChannels){.red = r, .green = g, .blue = b, .alpha = a};
}
#define MTLTextureSwizzleChannelsDefault (MTLTextureSwizzleChannelsMake(MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha))

/// A texture for another program.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(13.0))
@interface MTLSharedTextureHandle : NSObject <NSSecureCoding> {
@protected
    struct MTLSharedTextureHandlePrivate *_priv;
}
/// The device it belongs to.
@property (readonly) id<MTLDevice> _Nonnull device;
/// A name for looking at later.
@property (readonly, nullable) NSString *label;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLTextureUsage : NSUInteger;
typedef enum MTLTextureUsage MTLTextureUsage;

/// What a texture is used for.
enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLTextureUsage : NSUInteger {
    /// It isn't known.
    MTLTextureUsageUnknown = 0,
    /// Shader read.
    MTLTextureUsageShaderRead = 1,
    /// Shader write.
    MTLTextureUsageShaderWrite = 2,
    /// Render target.
    MTLTextureUsageRenderTarget = 4,
    /// Pixel format view.
    MTLTextureUsagePixelFormatView = 16,
    /// Shader atomic.
    MTLTextureUsageShaderAtomic API_AVAILABLE(macos(14.0), ios(17.0)) = 32
};
enum __attribute__((enum_extensibility(open))) MTLTextureCompressionType : NSInteger;
typedef enum MTLTextureCompressionType MTLTextureCompressionType;

/// Whether a texture can lose something.
enum API_AVAILABLE(macos(12.5), ios(15.0), tvos(16.0)) MTLTextureCompressionType : NSInteger {
    /// Lossless.
    MTLTextureCompressionTypeLossless = 0,
    /// Lossy.
    MTLTextureCompressionTypeLossy = 1
};

/// Describes a texture.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLTextureDescriptor : NSObject <NSCopying>
/// Describes a usual texture of this kind.
+ (nonnull MTLTextureDescriptor *)texture2DDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height mipmapped:(BOOL)mipmapped;
/// Describes a usual texture of this kind.
+ (nonnull MTLTextureDescriptor *)textureCubeDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat size:(NSUInteger)size mipmapped:(BOOL)mipmapped;
/// Describes a usual texture of this kind.
+ (nonnull MTLTextureDescriptor *)textureBufferDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width resourceOptions:(MTLResourceOptions)resourceOptions usage:(MTLTextureUsage)usage API_AVAILABLE(macos(10.14), ios(12.0));
/// The texture type.
@property (readwrite, nonatomic) MTLTextureType textureType;
/// The pixel format.
@property (readwrite, nonatomic) MTLPixelFormat pixelFormat;
/// The width.
@property (readwrite, nonatomic) NSUInteger width;
/// The height.
@property (readwrite, nonatomic) NSUInteger height;
/// The depth.
@property (readwrite, nonatomic) NSUInteger depth;
/// How many there are: mipmap level.
@property (readwrite, nonatomic) NSUInteger mipmapLevelCount;
/// How many there are: sample.
@property (readwrite, nonatomic) NSUInteger sampleCount;
/// The array length.
@property (readwrite, nonatomic) NSUInteger arrayLength;
/// The resource options.
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions;
/// The cpu cache mode.
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode API_AVAILABLE(ios(9.0), macos(10.11));
/// The storage mode.
@property (readwrite, nonatomic) MTLStorageMode storageMode API_AVAILABLE(ios(9.0), macos(10.11));
/// The hazard tracking mode.
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
/// The usage.
@property (readwrite, nonatomic) MTLTextureUsage usage API_AVAILABLE(ios(9.0), macos(10.11));
/// Whether this is so: allow GPU optimized contents.
@property (readwrite, nonatomic) BOOL allowGPUOptimizedContents API_AVAILABLE(ios(12.0), macos(10.14));
/// The compression type.
@property (readwrite, nonatomic) MTLTextureCompressionType compressionType API_AVAILABLE(ios(15.0), macos(12.5), tvos(16.0));
/// The swizzle.
@property (readwrite, nonatomic) MTLTextureSwizzleChannels swizzle API_AVAILABLE(ios(13.0), macos(10.15));
/// The placement sparse page size.
@property (readwrite, nonatomic) MTLSparsePageSize placementSparsePageSize API_AVAILABLE(ios(26.0), macos(26.0));
@end

/// Describes another way to see a texture.
__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTextureViewDescriptor : NSObject <NSCopying>
/// The pixel format.
@property (readwrite, nonatomic) MTLPixelFormat pixelFormat;
/// The texture type.
@property (readwrite, nonatomic) MTLTextureType textureType;
/// The level range.
@property (readwrite, nonatomic) NSRange levelRange;
/// The slice range.
@property (readwrite, nonatomic) NSRange sliceRange;
/// The swizzle.
@property (readwrite, nonatomic) MTLTextureSwizzleChannels swizzle;
/// The min LOD.
@property (readwrite, nonatomic) float minLOD API_AVAILABLE(ios(27.0), macos(27.0));
@end

/// An image for a GPU.
API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLTexture <MTLResource>
/// The root resource.
@property (readonly, nullable) id<MTLResource> rootResource API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.11, 10.12));
/// The parent texture.
@property (readonly, nullable) id<MTLTexture> parentTexture API_AVAILABLE(ios(9.0), macos(10.11));
/// The parent relative level.
@property (readonly) NSUInteger parentRelativeLevel API_AVAILABLE(ios(9.0), macos(10.11));
/// The parent relative slice.
@property (readonly) NSUInteger parentRelativeSlice API_AVAILABLE(ios(9.0), macos(10.11));
/// The buffer.
@property (readonly, nullable) id<MTLBuffer> buffer API_AVAILABLE(ios(9.0), macos(10.12));
/// Where it starts, in bytes: buffer.
@property (readonly) NSUInteger bufferOffset API_AVAILABLE(ios(9.0), macos(10.12));
/// The buffer bytes per row.
@property (readonly) NSUInteger bufferBytesPerRow API_AVAILABLE(ios(9.0), macos(10.12));
/// The iosurface.
@property (readonly, nullable) IOSurfaceRef iosurface API_AVAILABLE(ios(11.0), macos(10.11));
/// The iosurface plane.
@property (readonly) NSUInteger iosurfacePlane API_AVAILABLE(ios(11.0), macos(10.11));
/// The texture type.
@property (readonly) MTLTextureType textureType;
/// The pixel format.
@property (readonly) MTLPixelFormat pixelFormat;
/// The width.
@property (readonly) NSUInteger width;
/// The height.
@property (readonly) NSUInteger height;
/// The depth.
@property (readonly) NSUInteger depth;
/// How many there are: mipmap level.
@property (readonly) NSUInteger mipmapLevelCount;
/// How many there are: sample.
@property (readonly) NSUInteger sampleCount;
/// The array length.
@property (readonly) NSUInteger arrayLength;
/// The usage.
@property (readonly) MTLTextureUsage usage;
/// Whether this is so: shareable.
@property (readonly, getter=isShareable) BOOL shareable API_AVAILABLE(ios(13.0), macos(10.14));
/// Whether this is so: framebuffer only.
@property (readonly, getter=isFramebufferOnly) BOOL framebufferOnly;
@optional
/// The first mipmap in tail.
@property (readonly) NSUInteger firstMipmapInTail API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
/// The tail size in bytes.
@property (readonly) NSUInteger tailSizeInBytes API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
/// Whether this is so: is sparse.
@property (readonly) BOOL isSparse API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@required
/// Whether this is so: allow GPU optimized contents.
@property (readonly) BOOL allowGPUOptimizedContents API_AVAILABLE(ios(12.0), macos(10.14));
/// The compression type.
@property (readonly) MTLTextureCompressionType compressionType API_AVAILABLE(ios(15.0), macos(12.5), tvos(16.0));
/// Its number for shaders.
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
/// Copies data out of it.
- (void)getBytes:(nonnull void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice;
/// Copies data into it.
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice withBytes:(nonnull const void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage;
/// Copies data out of it.
- (void)getBytes:(nonnull void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level;
/// Copies data into it.
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level withBytes:(nonnull const void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow;
/// Makes a texture view.
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat;
/// Makes a texture view.
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levelRange slices:(NSRange)sliceRange API_AVAILABLE(macos(10.11), ios(9.0));
/// Makes a shared texture handle.
- (nullable MTLSharedTextureHandle *)newSharedTextureHandle API_AVAILABLE(macos(10.14), ios(13.0));
/// Makes a texture view.
- (nullable id<MTLTexture>)newTextureViewWithDescriptor:(nonnull MTLTextureViewDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
/// The remote storage texture.
@property (readonly, nullable) id<MTLTexture> remoteStorageTexture API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// Makes a remote texture view.
- (nullable id<MTLTexture>)newRemoteTextureViewForDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
/// The swizzle.
@property (readonly, nonatomic) MTLTextureSwizzleChannels swizzle API_AVAILABLE(ios(13.0), macos(10.15));
/// Makes a texture view.
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levelRange slices:(NSRange)sliceRange swizzle:(MTLTextureSwizzleChannels)swizzle API_AVAILABLE(macos(10.15), ios(13.0));
/// The sparse texture tier.
@property (readonly) MTLTextureSparseTier sparseTextureTier API_AVAILABLE(ios(26.0), macos(26.0));
/// The min LOD.
@property (readonly) float minLOD API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
