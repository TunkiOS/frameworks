#pragma once
#import <Foundation/Foundation.h>
#import <QuartzCore/CABase.h>
#import <QuartzCore/CALayer.h>
#import <CoreVideo/CVBase.h>

@protocol MTLTexture;
NS_ASSUME_NONNULL_BEGIN

/// A renderer that draws a layer tree into an application-specified destination.
API_AVAILABLE(macos(10.5), ios(2.0), tvos(9.0)) API_UNAVAILABLE(watchos)
@interface CARenderer : NSObject
{
@private
  struct CARendererPriv *_priv;
}
/// Creates a renderer for an OpenGL destination.
+ (CARenderer *)rendererWithCGLContext:(void *)ctx options:(nullable NSDictionary *)dict
    API_DEPRECATED("OpenGL is deprecated", macos(10.5, 10.14), macCatalyst(13.1, 13.1))
    API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// Creates a renderer for a Metal texture.
+ (CARenderer *)rendererWithMTLTexture:(id<MTLTexture>)tex options:(nullable NSDictionary *)dict
    API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0)) API_UNAVAILABLE(watchos);
/// The root layer.
@property (nullable, strong) CALayer *layer;
/// Bounds of the rendering destination.
@property CGRect bounds;
/// Starts a frame at the specified time.
- (void)beginFrameAtTime:(CFTimeInterval)t timeStamp:(nullable CVTimeStamp *)ts;
/// Returns the region that needs updating.
- (CGRect)updateBounds;
/// Adds a rectangle to the update region.
- (void)addUpdateRect:(CGRect)r;
/// Renders the current frame.
- (void)render;
/// Returns the next time the renderer needs updating.
- (CFTimeInterval)nextFrameTime;
/// Completes the current frame.
- (void)endFrame;
/// Changes the destination Metal texture.
- (void)setDestination:(id<MTLTexture>)tex;
@end

/// Specifies a renderer's output color space.
extern NSString * const kCARendererColorSpace API_AVAILABLE(macos(10.6), ios(2.0), tvos(9.0)) API_UNAVAILABLE(watchos);
/// Specifies a Metal command queue for renderer submissions.
extern NSString * const kCARendererMetalCommandQueue API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) API_UNAVAILABLE(watchos);

NS_ASSUME_NONNULL_END
