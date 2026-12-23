#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <CoreImage/CIImage.h>
#include <CoreImage/CIVector.h>
#include <IOSurface/IOSurface.h>
#include <IOSurface/IOSurfaceObjC.h>

@protocol MTLTexture;
@protocol MTLCommandBuffer;
@protocol CIImageProcessorInput;
@protocol CIImageProcessorOutput;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// Computes pixels with code of one's own, in a subclass.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface CIImageProcessorKernel : NSObject
/// Fills in the output. Subclasses have this.
+ (BOOL)processWithInputs:(nullable NSArray<id<CIImageProcessorInput>> *)inputs arguments:(nullable NSDictionary<NSString *,id> *)arguments output:(nonnull id<CIImageProcessorOutput>)output error:(NSError * _Nullable * _Nullable)error;
/// The part of an input that a part of the output needs; the same part unless a subclass differs.
+ (CGRect)roiForInput:(int)inputIndex arguments:(nullable NSDictionary<NSString *,id> *)arguments outputRect:(CGRect)outputRect;
/// The same, as several parts.
+ (nonnull NSArray<CIVector *> *)roiTileArrayForInput:(int)inputIndex arguments:(nullable NSDictionary<NSString *,id> *)arguments outputRect:(CGRect)outputRect API_AVAILABLE(macos(14.0));
/// The format an input comes in, or 0 for the context's own.
+ (CIFormat)formatForInputAtIndex:(int)inputIndex;
/// The format of the output, or 0 for the context's own.
@property (readonly, class) CIFormat outputFormat;
/// Whether the output has no clear pixels.
@property (readonly, class) bool outputIsOpaque API_AVAILABLE(macos(10.13));
/// Whether the CPU reads the inputs.
@property (readonly, class) bool synchronizeInputs;
/// An image that the code computes when it is drawn.
+ (nullable CIImage *)applyWithExtent:(CGRect)extent inputs:(nullable NSArray<CIImage *> *)inputs arguments:(nullable NSDictionary<NSString *,id> *)arguments error:(NSError * _Nullable * _Nullable)error;
@end

/// Several outputs at once.
@interface CIImageProcessorKernel(MultipleOutputSupport)
/// Fills in the outputs. Subclasses have this.
+ (BOOL)processWithInputs:(nullable NSArray<id<CIImageProcessorInput>> *)inputs arguments:(nullable NSDictionary<NSString *,id> *)arguments outputs:(nonnull NSArray<id<CIImageProcessorOutput>> *)outputs error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0));
/// The format of one output.
+ (CIFormat)outputFormatAtIndex:(int)outputIndex arguments:(nullable NSDictionary<NSString *,id> *)arguments API_AVAILABLE(macos(26.0));
/// Images that the code computes together.
+ (nullable NSArray<CIImage *> *)applyWithExtents:(nonnull NSArray<CIVector *> *)extents inputs:(nullable NSArray<CIImage *> *)inputs arguments:(nullable NSDictionary<NSString *,id> *)arguments error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(26.0));
@end

/// Output in tiles.
@interface CIImageProcessorKernel(TiledOutputSupport)
/// An image that the code computes tile by tile.
+ (nullable CIImage *)applyWithTiledExtent:(nonnull NSArray<CIVector *> *)tileExtents inputs:(nullable NSArray<CIImage *> *)inputs arguments:(nullable NSDictionary<NSString *,id> *)args error:(NSError * _Nullable * _Nullable)error __attribute__((swift_name("apply(tiledExtent:inputs:arguments:)"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
@end

/// The pixels that the code reads.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@protocol CIImageProcessorInput
/// The part of the image it holds.
@property (readonly, nonatomic) CGRect region;
/// The number of bytes from one row to the next.
@property (readonly, nonatomic) size_t bytesPerRow;
/// The format of the pixels.
@property (readonly, nonatomic) CIFormat format;
/// The first pixel of the top row.
@property (readonly, nonatomic) const void *baseAddress __attribute__((objc_returns_inner_pointer));
/// A surface with the pixels.
@property (readonly, nonatomic) IOSurfaceRef _Nonnull surface;
/// The pixels as a pixel buffer, or nil.
@property (readonly, nonatomic, nullable) CVPixelBufferRef pixelBuffer;
/// The pixels as a texture, or nil.
@property (readonly, nonatomic, nullable) id<MTLTexture> metalTexture;
/// A number that differs for different content.
@property (readonly, nonatomic) uint64_t digest API_AVAILABLE(macos(13.0));
/// Which of the parts this is.
@property (readonly, nonatomic) NSUInteger roiTileIndex API_AVAILABLE(macos(14.0));
/// The number of parts.
@property (readonly, nonatomic) NSUInteger roiTileCount API_AVAILABLE(macos(14.0));
@end

/// The pixels that the code writes.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@protocol CIImageProcessorOutput
/// The part of the image it holds.
@property (readonly, nonatomic) CGRect region;
/// The number of bytes from one row to the next.
@property (readonly, nonatomic) size_t bytesPerRow;
/// The format of the pixels.
@property (readonly, nonatomic) CIFormat format;
/// The first pixel of the top row.
@property (readonly, nonatomic) void *baseAddress __attribute__((objc_returns_inner_pointer));
/// A surface with the pixels.
@property (readonly, nonatomic) IOSurfaceRef _Nonnull surface;
/// The pixels as a pixel buffer, or nil.
@property (readonly, nonatomic, nullable) CVPixelBufferRef pixelBuffer;
/// The pixels as a texture, or nil.
@property (readonly, nonatomic, nullable) id<MTLTexture> metalTexture;
/// Where commands for the texture go, or nil.
@property (readonly, nonatomic, nullable) id<MTLCommandBuffer> metalCommandBuffer;
/// A number that differs for different content.
@property (readonly, nonatomic) uint64_t digest API_AVAILABLE(macos(13.0));
/// A surface for use on the way.
- (nullable IOSurface *)temporarySurfaceWithIdentifier:(nonnull NSString *)identifier format:(OSType)format width:(size_t)width height:(size_t)height __attribute__((swift_name("temporarySurface(identifier:format:width:height:)"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// A pixel buffer for use on the way.
- (nullable CVPixelBufferRef)temporaryPixelBufferWithIdentifier:(nonnull NSString *)identifier format:(OSType)format width:(size_t)width height:(size_t)height attributes:(nullable NSDictionary *)attributes __attribute__((swift_name("temporaryPixelBuffer(identifier:format:width:height:attributes:)"))) API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) __attribute__((cf_returns_not_retained));
@end

#endif

#ifdef __cplusplus
}
#endif
