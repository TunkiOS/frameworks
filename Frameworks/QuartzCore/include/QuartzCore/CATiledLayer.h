#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer meant to be drawn in pieces, at several levels of detail. This
/// class keeps the tile size and the levels; it makes no tiles.
API_AVAILABLE(macos(10.5), ios(2.0), macCatalyst(13.1))
@interface CATiledLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// How long a new tile takes to fade in, in seconds; a quarter of one.
+ (CFTimeInterval)fadeDuration;
/// How many levels of detail the layer keeps, each half the size of the one before; 1 at first.
@property size_t levelsOfDetail;
/// How many levels of detail beyond the full size, larger than it, are kept; 0 at first.
@property size_t levelsOfDetailBias;
/// The size of one tile, in pixels; 256 by 256 at first.
@property CGSize tileSize;

@end

NS_ASSUME_NONNULL_END
