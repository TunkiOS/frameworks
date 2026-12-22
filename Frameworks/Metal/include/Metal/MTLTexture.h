#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Metal/MTLDefines.h>
#import <Metal/MTLResource.h>
#import <Metal/MTLBuffer.h>
#import <Metal/MTLTypes.h>
#import <IOSurface/IOSurface.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MTLTextureType : NSUInteger;
typedef enum MTLTextureType MTLTextureType;

enum API_AVAILABLE(macos(10.11), ios(8.0)) MTLTextureType : NSUInteger {
    MTLTextureType1D = 0,
    MTLTextureType1DArray = 1,
    MTLTextureType2D = 2,
    MTLTextureType2DArray = 3,
    MTLTextureType2DMultisample = 4,
    MTLTextureTypeCube = 5,
    MTLTextureTypeCubeArray API_AVAILABLE(macos(10.11), ios(11.0)) = 6,
    MTLTextureType3D = 7,
    MTLTextureType2DMultisampleArray API_AVAILABLE(macos(10.14), ios(14.0), tvos(16.0)) = 8,
    MTLTextureTypeTextureBuffer API_AVAILABLE(macos(10.14), ios(12.0)) = 9
};
enum __attribute__((enum_extensibility(open))) MTLTextureSwizzle : uint8_t;
typedef enum MTLTextureSwizzle MTLTextureSwizzle;

enum API_AVAILABLE(macos(10.15), ios(13.0)) MTLTextureSwizzle : uint8_t {
    MTLTextureSwizzleZero = 0,
    MTLTextureSwizzleOne = 1,
    MTLTextureSwizzleRed = 2,
    MTLTextureSwizzleGreen = 3,
    MTLTextureSwizzleBlue = 4,
    MTLTextureSwizzleAlpha = 5
};

typedef struct {
    MTLTextureSwizzle red;
    MTLTextureSwizzle green;
    MTLTextureSwizzle blue;
    MTLTextureSwizzle alpha;
} MTLTextureSwizzleChannels API_AVAILABLE(macos(10.15), ios(13.0));
NS_INLINE MTLTextureSwizzleChannels MTLTextureSwizzleChannelsMake(MTLTextureSwizzle r, MTLTextureSwizzle g, MTLTextureSwizzle b, MTLTextureSwizzle a) {
    return (MTLTextureSwizzleChannels){.red = r, .green = g, .blue = b, .alpha = a};
}
#define MTLTextureSwizzleChannelsDefault (MTLTextureSwizzleChannelsMake(MTLTextureSwizzleRed, MTLTextureSwizzleGreen, MTLTextureSwizzleBlue, MTLTextureSwizzleAlpha))

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.14), ios(13.0))
@interface MTLSharedTextureHandle : NSObject <NSSecureCoding> {
@protected
    struct MTLSharedTextureHandlePrivate *_priv;
}
@property (readonly) id<MTLDevice> _Nonnull device;
@property (readonly, nullable) NSString *label;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) MTLTextureUsage : NSUInteger;
typedef enum MTLTextureUsage MTLTextureUsage;

enum API_AVAILABLE(macos(10.11), ios(9.0)) MTLTextureUsage : NSUInteger {
    MTLTextureUsageUnknown = 0,
    MTLTextureUsageShaderRead = 1,
    MTLTextureUsageShaderWrite = 2,
    MTLTextureUsageRenderTarget = 4,
    MTLTextureUsagePixelFormatView = 16,
    MTLTextureUsageShaderAtomic API_AVAILABLE(macos(14.0), ios(17.0)) = 32
};
enum __attribute__((enum_extensibility(open))) MTLTextureCompressionType : NSInteger;
typedef enum MTLTextureCompressionType MTLTextureCompressionType;

enum API_AVAILABLE(macos(12.5), ios(15.0), tvos(16.0)) MTLTextureCompressionType : NSInteger {
    MTLTextureCompressionTypeLossless = 0,
    MTLTextureCompressionTypeLossy = 1
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.11), ios(8.0))
@interface MTLTextureDescriptor : NSObject <NSCopying>
+ (nonnull MTLTextureDescriptor *)texture2DDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width height:(NSUInteger)height mipmapped:(BOOL)mipmapped;
+ (nonnull MTLTextureDescriptor *)textureCubeDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat size:(NSUInteger)size mipmapped:(BOOL)mipmapped;
+ (nonnull MTLTextureDescriptor *)textureBufferDescriptorWithPixelFormat:(MTLPixelFormat)pixelFormat width:(NSUInteger)width resourceOptions:(MTLResourceOptions)resourceOptions usage:(MTLTextureUsage)usage API_AVAILABLE(macos(10.14), ios(12.0));
@property (readwrite, nonatomic) MTLTextureType textureType;
@property (readwrite, nonatomic) MTLPixelFormat pixelFormat;
@property (readwrite, nonatomic) NSUInteger width;
@property (readwrite, nonatomic) NSUInteger height;
@property (readwrite, nonatomic) NSUInteger depth;
@property (readwrite, nonatomic) NSUInteger mipmapLevelCount;
@property (readwrite, nonatomic) NSUInteger sampleCount;
@property (readwrite, nonatomic) NSUInteger arrayLength;
@property (readwrite, nonatomic) MTLResourceOptions resourceOptions;
@property (readwrite, nonatomic) MTLCPUCacheMode cpuCacheMode API_AVAILABLE(ios(9.0), macos(10.11));
@property (readwrite, nonatomic) MTLStorageMode storageMode API_AVAILABLE(ios(9.0), macos(10.11));
@property (readwrite, nonatomic) MTLHazardTrackingMode hazardTrackingMode API_AVAILABLE(ios(13.0), macos(10.15));
@property (readwrite, nonatomic) MTLTextureUsage usage API_AVAILABLE(ios(9.0), macos(10.11));
@property (readwrite, nonatomic) BOOL allowGPUOptimizedContents API_AVAILABLE(ios(12.0), macos(10.14));
@property (readwrite, nonatomic) MTLTextureCompressionType compressionType API_AVAILABLE(ios(15.0), macos(12.5), tvos(16.0));
@property (readwrite, nonatomic) MTLTextureSwizzleChannels swizzle API_AVAILABLE(ios(13.0), macos(10.15));
@property (readwrite, nonatomic) MTLSparsePageSize placementSparsePageSize API_AVAILABLE(ios(26.0), macos(26.0));
@end

__attribute__((visibility("default"))) API_AVAILABLE(macos(26.0), ios(26.0))
@interface MTLTextureViewDescriptor : NSObject <NSCopying>
@property (readwrite, nonatomic) MTLPixelFormat pixelFormat;
@property (readwrite, nonatomic) MTLTextureType textureType;
@property (readwrite, nonatomic) NSRange levelRange;
@property (readwrite, nonatomic) NSRange sliceRange;
@property (readwrite, nonatomic) MTLTextureSwizzleChannels swizzle;
@property (readwrite, nonatomic) float minLOD API_AVAILABLE(ios(27.0), macos(27.0));
@end

API_AVAILABLE(ios(8.0), macos(10.11))
@protocol MTLTexture <MTLResource>
@property (readonly, nullable) id<MTLResource> rootResource API_DEPRECATED("No longer supported.", ios(8.0, 10.0), macos(10.11, 10.12));
@property (readonly, nullable) id<MTLTexture> parentTexture API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly) NSUInteger parentRelativeLevel API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly) NSUInteger parentRelativeSlice API_AVAILABLE(ios(9.0), macos(10.11));
@property (readonly, nullable) id<MTLBuffer> buffer API_AVAILABLE(ios(9.0), macos(10.12));
@property (readonly) NSUInteger bufferOffset API_AVAILABLE(ios(9.0), macos(10.12));
@property (readonly) NSUInteger bufferBytesPerRow API_AVAILABLE(ios(9.0), macos(10.12));
@property (readonly, nullable) IOSurfaceRef iosurface API_AVAILABLE(ios(11.0), macos(10.11));
@property (readonly) NSUInteger iosurfacePlane API_AVAILABLE(ios(11.0), macos(10.11));
@property (readonly) MTLTextureType textureType;
@property (readonly) MTLPixelFormat pixelFormat;
@property (readonly) NSUInteger width;
@property (readonly) NSUInteger height;
@property (readonly) NSUInteger depth;
@property (readonly) NSUInteger mipmapLevelCount;
@property (readonly) NSUInteger sampleCount;
@property (readonly) NSUInteger arrayLength;
@property (readonly) MTLTextureUsage usage;
@property (readonly, getter=isShareable) BOOL shareable API_AVAILABLE(ios(13.0), macos(10.14));
@property (readonly, getter=isFramebufferOnly) BOOL framebufferOnly;
@optional
@property (readonly) NSUInteger firstMipmapInTail API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@property (readonly) NSUInteger tailSizeInBytes API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@property (readonly) BOOL isSparse API_AVAILABLE(ios(13.0), macCatalyst(14.0), macos(11.0), tvos(16.0));
@required
@property (readonly) BOOL allowGPUOptimizedContents API_AVAILABLE(ios(12.0), macos(10.14));
@property (readonly) MTLTextureCompressionType compressionType API_AVAILABLE(ios(15.0), macos(12.5), tvos(16.0));
@property (readonly) MTLResourceID gpuResourceID API_AVAILABLE(ios(16.0), macos(13.0));
- (void)getBytes:(nonnull void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice;
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level slice:(NSUInteger)slice withBytes:(nonnull const void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow bytesPerImage:(NSUInteger)bytesPerImage;
- (void)getBytes:(nonnull void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow fromRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level;
- (void)replaceRegion:(MTLRegion)region mipmapLevel:(NSUInteger)level withBytes:(nonnull const void *)pixelBytes bytesPerRow:(NSUInteger)bytesPerRow;
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat;
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levelRange slices:(NSRange)sliceRange API_AVAILABLE(macos(10.11), ios(9.0));
- (nullable MTLSharedTextureHandle *)newSharedTextureHandle API_AVAILABLE(macos(10.14), ios(13.0));
- (nullable id<MTLTexture>)newTextureViewWithDescriptor:(nonnull MTLTextureViewDescriptor *)descriptor API_AVAILABLE(macos(26.0), ios(26.0));
@property (readonly, nullable) id<MTLTexture> remoteStorageTexture API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
- (nullable id<MTLTexture>)newRemoteTextureViewForDevice:(nonnull id<MTLDevice>)device API_DEPRECATED("No longer supported.", macos(10.15, 27.0)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic) MTLTextureSwizzleChannels swizzle API_AVAILABLE(ios(13.0), macos(10.15));
- (nullable id<MTLTexture>)newTextureViewWithPixelFormat:(MTLPixelFormat)pixelFormat textureType:(MTLTextureType)textureType levels:(NSRange)levelRange slices:(NSRange)sliceRange swizzle:(MTLTextureSwizzleChannels)swizzle API_AVAILABLE(macos(10.15), ios(13.0));
@property (readonly) MTLTextureSparseTier sparseTextureTier API_AVAILABLE(ios(26.0), macos(26.0));
@property (readonly) float minLOD API_AVAILABLE(ios(27.0), macos(27.0));
@end

#ifdef __cplusplus
}
#endif
