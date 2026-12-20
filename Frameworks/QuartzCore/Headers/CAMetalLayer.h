#import <QuartzCore/CALayer.h>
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
@interface CAMetalLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The GPU the textures are made on.
@property (nullable, strong) id<MTLDevice> device;
/// The GPU the system would choose; none here.
@property (nullable, readonly) id<MTLDevice> preferredDevice;
/// The format of the textures' pixels; 8-bit BGRA at first.
@property MTLPixelFormat pixelFormat;
/// Whether textures are only drawn into and shown, not sampled; yes at first.
@property BOOL framebufferOnly;
/// The size of the textures in pixels; the bounds' size times the contents scale until set.
@property CGSize drawableSize;
/// How many drawables may be in use at once, 2 or 3; 3 at first.
@property NSUInteger maximumDrawableCount;
/// Whether presenting waits for the layer's transaction; no at first.
@property BOOL presentsWithTransaction;
/// The color space the contents are interpreted in; none at first.
@property (nullable) CGColorSpaceRef colorspace;
/// Whether contents beyond the standard range are wanted; no at first.
@property BOOL wantsExtendedDynamicRangeContent;
/// Whether asking for a drawable gives up after a second; yes at first.
@property BOOL allowsNextDrawableTimeout;
/// Whether presenting waits for the display's refresh; yes at first.
@property BOOL displaySyncEnabled;

/// The next texture to draw into; nil when there is no device, the size is
/// under a pixel, or none comes free in a second (or at all, with timeouts off).
- (nullable id<CAMetalDrawable>)nextDrawable;

@end

NS_ASSUME_NONNULL_END
