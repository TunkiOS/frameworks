#import <QuartzCore/CALayer.h>

NS_ASSUME_NONNULL_BEGIN

/// A layer that shows what is behind it through its `filters`, as the
/// system's blurs and materials do. Its background color goes through the
/// filters too; its sublayers lie over the result. Not part of the public SDK.
@interface CABackdropLayer : CALayer

/// Makes a layer from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder;
/// Archiving is secure.
@property (class, readonly) BOOL supportsSecureCoding;

/// The scale of what is behind, for filtering; 1 at first. Kept only.
@property CGFloat scale;
/// Whether filtering may be done in place; no at first.
@property BOOL allowsInPlaceFiltering;
/// The group of backdrops that share what is behind them; none at first.
@property (nullable, copy) NSString *groupName;
/// Whether the window server takes part in filtering; yes at first.
@property BOOL windowServerAware;

/// The blur radius the layer's enabled filters ask for, in points; 0 without a blur.
- (CGFloat)_compatBlurRadius;
/// The saturation the layer's enabled filters ask for; 1 without a change.
- (CGFloat)_compatSaturation;

@end

NS_ASSUME_NONNULL_END
