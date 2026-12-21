#import <QuartzCore/CALayer.h>
#import <QuartzCore/CAEDRMetadata.h>
#import <Metal/Metal.h>

NS_ASSUME_NONNULL_BEGIN

@class CAMetalLayer;

/// A texture the GPU draws into that is then shown by a Metal layer.
@protocol CAMetalDrawable <MTLDrawable>
/// The texture to draw into.
@property (readonly) id<MTLTexture> texture;
/// The layer the drawable belongs to.
@property (readonly) CAMetalLayer *layer;
@end

/// A layer that shows what Metal draws. It hands out drawables over textures
/// of its device, up to its maximum at once, and takes them back when they
/// are presented or let go.
#if TARGET_OS_SIMULATOR
API_AVAILABLE(macos(10.11), ios(13.0), tvos(13.0))
#else
API_AVAILABLE(macos(10.11), ios(8.0), tvos(9.0), macCatalyst(13.1))
#endif
@interface CAMetalLayer : CALayer
{
@private
  struct _CAMetalLayerPrivate *_priv;
}

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The GPU the textures are made on.
@property (nullable, retain) id<MTLDevice> device;
/// The GPU the system would choose; none here.
@property (nullable, readonly) id<MTLDevice> preferredDevice API_AVAILABLE(macos(10.15), ios(13.0), macCatalyst(13.1));
/// The format of the textures' pixels; 8-bit BGRA at first.
@property MTLPixelFormat pixelFormat;
/// Whether textures are only drawn into and shown, not sampled; yes at first.
@property BOOL framebufferOnly;
/// The size of the textures in pixels; the bounds' size times the contents scale until set.
@property CGSize drawableSize;
/// How many drawables may be in use at once, 2 or 3; 3 at first.
@property NSUInteger maximumDrawableCount API_AVAILABLE(macos(10.13.2), ios(11.2), macCatalyst(13.1));
/// Whether presenting waits for the layer's transaction; no at first.
@property BOOL presentsWithTransaction;
/// The color space the contents are interpreted in; none at first.
@property (nullable) CGColorSpaceRef colorspace;
/// Whether contents beyond the standard range are wanted; no at first.
@property BOOL wantsExtendedDynamicRangeContent API_AVAILABLE(macos(10.11), ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Metadata supplied for extended dynamic range content.
@property (strong, nullable) CAEDRMetadata *EDRMetadata
    API_AVAILABLE(macos(10.15), ios(16.0)) API_UNAVAILABLE(tvos, watchos);
/// Options for the developer heads-up display.
@property (nullable, copy) NSDictionary *developerHUDProperties
    API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0)) API_UNAVAILABLE(watchos);
/// The residency set for the current device and drawable resources.
@property (nullable, readonly) id<MTLResidencySet> residencySet
    API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0)) API_UNAVAILABLE(watchos);
/// Whether asking for a drawable gives up after a second; yes at first.
@property BOOL allowsNextDrawableTimeout API_AVAILABLE(macos(10.13), ios(11.0), macCatalyst(13.1));
/// Whether presenting waits for the display's refresh; yes at first.
@property BOOL displaySyncEnabled API_AVAILABLE(macos(10.13), macCatalyst(13.1));

/// The next texture to draw into; nil when there is no device, the size is
/// under a pixel, or none comes free in a second (or at all, with timeouts off).
- (nullable id<CAMetalDrawable>)nextDrawable;

@end

NS_ASSUME_NONNULL_END
