#pragma once
#include <os/availability.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#include <CoreImage/CoreImageDefines.h>
#include <CoreImage/CIImage.h>
#include <CoreImage/CIContext.h>
#include <CoreImage/CIKernel.h>
#include <CoreVideo/CoreVideo.h>
#include <IOSurface/IOSurfaceObjC.h>
#include <Metal/MTLPixelFormat.h>

@protocol MTLTexture;
@protocol MTLCommandBuffer;
@class CIRenderDestination;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CIRenderDestinationAlphaMode : NSUInteger;
typedef enum CIRenderDestinationAlphaMode CIRenderDestinationAlphaMode;

/// What a destination does with alpha.
enum CIRenderDestinationAlphaMode : NSUInteger {
    /// Writes 1, and the colors multiplied by the alpha.
    CIRenderDestinationAlphaNone = 0,
    /// Writes colors multiplied by their alpha.
    CIRenderDestinationAlphaPremultiplied = 1,
    /// Writes colors that aren't multiplied by their alpha.
    CIRenderDestinationAlphaUnpremultiplied = 2
};

/// Where a context writes pixels, and how.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIRenderDestination : NSObject {
@protected
    void *_priv;
}
/// Writes to a pixel buffer.
- (nonnull instancetype)initWithPixelBuffer:(nonnull CVPixelBufferRef)pixelBuffer;
/// Writes to a surface.
- (nonnull instancetype)initWithIOSurface:(nonnull IOSurface *)surface;
/// Writes to a texture.
- (nonnull instancetype)initWithMTLTexture:(nonnull id<MTLTexture>)texture commandBuffer:(nullable id<MTLCommandBuffer>)commandBuffer;
/// Writes to a texture that a block returns when it is needed.
- (nonnull instancetype)initWithWidth:(NSUInteger)width height:(NSUInteger)height pixelFormat:(MTLPixelFormat)pixelFormat commandBuffer:(nullable id<MTLCommandBuffer>)commandBuffer mtlTextureProvider:(nullable id<MTLTexture> _Nonnull (^)(void))block;
/// Describes an OpenGL texture. Nothing is written to it.
- (nonnull instancetype)initWithGLTexture:(unsigned int)texture target:(unsigned int)target width:(NSUInteger)width height:(NSUInteger)height;
/// Writes to memory.
- (nonnull instancetype)initWithBitmapData:(nonnull void *)data width:(NSUInteger)width height:(NSUInteger)height bytesPerRow:(NSUInteger)bytesPerRow format:(CIFormat)format;
/// The width, in pixels.
@property (readonly) NSUInteger width;
/// The height, in pixels.
@property (readonly) NSUInteger height;
/// What is done with alpha.
@property CIRenderDestinationAlphaMode alphaMode;
/// Whether the image's top row comes first.
@property (getter=isFlipped) BOOL flipped;
/// Whether noise hides the steps between colors.
@property (getter=isDithered) BOOL dithered;
/// Whether values are kept between 0 and 1.
@property (getter=isClamped) BOOL clamped;
/// The color space of the pixels, or nil if colors aren't matched.
@property (nonatomic, nullable) CGColorSpaceRef colorSpace;
/// How the image is blended with what is there, or nil to replace it.
@property (retain, nonatomic, nullable) CIBlendKernel *blendKernel;
/// Whether it is blended in the destination's color space.
@property BOOL blendsInDestinationColorSpace;
/// Where a record of the GPU's work would go. None is made.
@property (retain, nonatomic, nullable) NSURL *captureTraceURL API_AVAILABLE(macos(26.0));
@end

/// What a finished task did.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIRenderInfo : NSObject {
@protected
    void *_priv;
}
/// The time it took.
@property (readonly) NSTimeInterval kernelExecutionTime;
/// The time spent on compiling, which is 0.
@property (readonly) NSTimeInterval kernelCompileTime API_AVAILABLE(macos(14.0));
/// The number of passes.
@property (readonly) NSInteger passCount;
/// The number of pixels computed.
@property (readonly) NSInteger pixelsProcessed;
@end

/// Work that a context has been given.
__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13))
@interface CIRenderTask : NSObject {
@protected
    void *_priv;
}
/// The number of pixels it will compute.
@property (readonly) NSInteger plannedPixelsProcessed API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// The number of pixels it will compute twice.
@property (readonly) NSInteger plannedPixelsOverdrawn API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// The number of passes it will take.
@property (readonly) NSInteger plannedPassCount API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// The most memory it will use.
@property (readonly) NSInteger plannedPeakMemory API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Waits for the end, and tells what was done; nil and an error if it failed.
- (nullable CIRenderInfo *)waitUntilCompletedAndReturnError:(NSError * _Nullable * _Nullable)error;
@end

/// Renders to destinations.
@interface CIContext(CIRenderDestination)
/// Writes a part of an image, with its corner at a point.
- (nullable CIRenderTask *)startTaskToRender:(nonnull CIImage *)image fromRect:(CGRect)fromRect toDestination:(nonnull CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
/// Writes an image, which keeps its place.
- (nullable CIRenderTask *)startTaskToRender:(nonnull CIImage *)image toDestination:(nonnull CIRenderDestination *)destination error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
/// Tells whether a render would work.
- (BOOL)prepareRender:(nonnull CIImage *)image fromRect:(CGRect)fromRect toDestination:(nonnull CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
/// Tells what a render would take, without doing it.
- (nullable CIRenderTask *)estimateRender:(nonnull CIImage *)image fromRect:(CGRect)fromRect toDestination:(nonnull CIRenderDestination *)destination atPoint:(CGPoint)atPoint error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos);
/// Makes a destination clear.
- (nullable CIRenderTask *)startTaskToClear:(nonnull CIRenderDestination *)destination error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.13));
@end

#endif

#ifdef __cplusplus
}
#endif
